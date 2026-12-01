import 'package:flutter/material.dart';

import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';
import 'auth_widgets.dart';

const _monthsShort = [
  'Jan',
  'Fev',
  'Mar',
  'Abr',
  'Mai',
  'Jun',
  'Jul',
  'Ago',
  'Set',
  'Out',
  'Nov',
  'Dez',
];

/// Diálogo "Mês e ano de nascimento" (redesign 2.0), usado em adicionar e
/// editar pet. Mantém os limites: ano entre 2000 e o atual, sem meses futuros.
/// Retorna (ano, mês) ou null se cancelado.
Future<(int, int)?> showVvMonthYearPicker(
  BuildContext context, {
  int? year,
  int? month,
}) {
  final now = DateTime.now();
  var y = year ?? now.year;
  var m = month ?? now.month;
  return showDialog<(int, int)>(
    context: context,
    barrierColor: Vv2.scrim,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setS) {
        if (y == now.year && m > now.month) m = now.month;
        Widget stepBtn(VvFn icon, String label, VoidCallback? onTap) =>
            IconButton(
              tooltip: label,
              constraints: const BoxConstraints(
                minWidth: Vv2.tapMin,
                minHeight: Vv2.tapMin,
              ),
              onPressed: onTap,
              icon: VvIcon(
                icon,
                color: onTap == null ? Vv2.divider : Vv2.primary,
              ),
            );
        return Dialog(
          backgroundColor: Vv2.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: Vv2.gutter),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Vv2.rOverlay + 4),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Mês e ano de nascimento',
                    style: Vv2.t(22, 28, 700, color: Vv2.text),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                  decoration: BoxDecoration(
                    color: Vv2Pastel.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Vv2.onPrimaryContainer, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ano',
                              style: Vv2.t(
                                12,
                                16,
                                600,
                                color: Vv2.textSecondary,
                              ),
                            ),
                            Text(
                              '$y',
                              style: Vv2.t(17, 24, 500, color: Vv2.text),
                            ),
                          ],
                        ),
                      ),
                      stepBtn(
                        VvFn.decrease,
                        'Ano anterior',
                        y > 2000 ? () => setS(() => y--) : null,
                      ),
                      stepBtn(
                        VvFn.increase,
                        'Próximo ano',
                        y < now.year ? () => setS(() => y++) : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: MediaQuery.textScalerOf(ctx).scale(10) > 12.5
                      ? 3
                      : 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.5,
                  children: List.generate(12, (i) {
                    final sel = m == i + 1;
                    final disabled = y == now.year && i + 1 > now.month;
                    return Semantics(
                      selected: sel,
                      button: true,
                      enabled: !disabled,
                      child: Material(
                        color: sel
                            ? Vv2.pressedSurface
                            : (disabled ? Vv2.canvas : Vv2Pastel.cream),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: sel
                                ? Vv2.onPrimaryContainer
                                : Vv2.pressedSurface,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: disabled ? null : () => setS(() => m = i + 1),
                          child: Center(
                            child: Text(
                              _monthsShort[i],
                              style: Vv2.t(
                                14,
                                18,
                                sel ? 700 : 600,
                                color: disabled ? Vv2.divider : Vv2.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, Vv2.tapMin),
                          foregroundColor: Vv2.primary,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Cancelar',
                          style: Vv2.t(15, 20, 700, color: Vv2.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: VvPillButton(
                        label: 'Confirmar',
                        onTap: () => Navigator.pop(ctx, (y, m)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
