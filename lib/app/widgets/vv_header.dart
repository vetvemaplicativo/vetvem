import 'package:flutter/material.dart';

import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';

/// Cabeçalho em degradê com botão de voltar circular branco e título à
/// esquerda (padrão das telas do redesign 2.0).
class VvGradientHeader extends StatelessWidget {
  final String title;

  /// Sem [onBack], o botão de voltar não aparece (telas obrigatórias).
  final VoidCallback? onBack;
  final VvFn backIcon;
  final String backTooltip;

  /// Espaço extra embaixo quando o conteúdo sobe sobre o degradê.
  final double bottom;

  /// Ação opcional à direita (ex.: PDF).
  final Widget? trailing;
  const VvGradientHeader({
    super.key,
    required this.title,
    this.onBack,
    this.backIcon = VvFn.back,
    this.backTooltip = 'Voltar',
    this.bottom = 20,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: Vv2.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(Vv2.gutter, 12, Vv2.gutter, bottom),
          child: Row(
            children: [
              if (onBack != null) ...[
                Material(
                  color: Vv2.surface,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: backTooltip,
                    onPressed: onBack,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: VvIcon(
                      backIcon,
                      size: 20,
                      color: Vv2.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: Vv2.t(26, 32, 700)),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
