import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/vv2/vv2_tokens.dart';

/// Variantes do aviso rápido (redesign 2.0).
enum VvSnackKind { success, error, attention }

/// Aviso rápido único do app. Assinatura compatível com `Get.snackbar` para
/// substituição direta: os parâmetros de estilo antigos (cor, posição,
/// margem, raio) são aceitos e ignorados; a cor de fundo antiga serve só como
/// pista da variante quando `kind` não é informado.
void vvSnack(
  String title,
  String message, {
  VvSnackKind? kind,
  SnackPosition? snackPosition,
  Color? backgroundColor,
  Color? colorText,
  Duration? duration,
  Widget? icon,
  EdgeInsets? margin,
  double? borderRadius,
}) {
  final k = kind ?? _inferKind(title, message, backgroundColor);
  final overlay = Get.key.currentState?.overlay;
  if (overlay == null) return;
  _current?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _VvSnackHost(
      kind: k,
      title: title,
      message: message,
      duration: duration ?? const Duration(seconds: 3),
      onDone: () {
        if (_current == entry) _current = null;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

OverlayEntry? _current;

class _VvSnackHost extends StatefulWidget {
  final VvSnackKind kind;
  final String title, message;
  final Duration duration;
  final VoidCallback onDone;
  const _VvSnackHost(
      {required this.kind,
      required this.title,
      required this.message,
      required this.duration,
      required this.onDone});
  @override
  State<_VvSnackHost> createState() => _VvSnackHostState();
}

class _VvSnackHostState extends State<_VvSnackHost>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220));
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _c.forward();
    Future.delayed(widget.duration, _close);
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final insets = mq.viewInsets.bottom;
    // Acima do teclado quando aberto; senão acima da barra de navegação fixa.
    final bottom = insets > 0 ? insets + 12 : mq.padding.bottom + Vv2.navMin + 24;
    final (bg, fg, iconData) = switch (widget.kind) {
      VvSnackKind.success => (
          const Color(0xFFE3F0E2),
          Vv2.successFg,
          Icons.check_rounded
        ),
      VvSnackKind.error => (
          const Color(0xFFF8E1E1),
          const Color(0xFF7A1F1F),
          Icons.close_rounded
        ),
      VvSnackKind.attention => (
          const Color(0xFFFFF0CC),
          const Color(0xFF5A3A00),
          Icons.priority_high_rounded
        ),
    };
    final label =
        widget.title.isEmpty ? widget.message : '${widget.title}. ${widget.message}';
    return Positioned(
      left: Vv2.gutter,
      right: Vv2.gutter,
      bottom: bottom,
      child: FadeTransition(
        opacity: _c,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.3), end: Offset.zero)
              .animate(CurvedAnimation(parent: _c, curve: Curves.easeOut)),
          child: Dismissible(
            key: const ValueKey('vv_snack'),
            direction: DismissDirection.horizontal,
            onDismissed: (_) => widget.onDone(),
            child: Semantics(
              liveRegion: true,
              label: label,
              excludeSemantics: true,
              child: Material(
                color: bg,
                elevation: 0,
                borderRadius: BorderRadius.circular(Vv2.rCard),
                shadowColor: Colors.black26,
                child: InkWell(
                  borderRadius: BorderRadius.circular(Vv2.rCard),
                  onTap: _close,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration:
                              BoxDecoration(color: fg, shape: BoxShape.circle),
                          child: Icon(iconData, size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.title.isNotEmpty)
                                Text(widget.title,
                                    style: Vv2.t(15, 20, 700, color: fg)),
                              Text(widget.message,
                                  style: Vv2.t(13.5, 19, 500, color: fg)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

VvSnackKind _inferKind(String title, String message, Color? bg) {
  if (bg != null) {
    final v = bg.toARGB32();
    if (v == 0xFF22C55E ||
        v == Vv2.successFg.toARGB32() ||
        v == 0xFF4CAF50 ||
        v == 0xFF10B981) {
      return VvSnackKind.success;
    }
    if (v == 0xFFEF4444 || v == 0xFFE53935 || v == 0xFFDC2626) {
      return VvSnackKind.error;
    }
  }
  final t = title.toLowerCase();
  if (RegExp(
    r'erro|recusad|não foi possível|inválid|não encontrad|sem conexão',
  ).hasMatch(t)) {
    return VvSnackKind.error;
  }
  if (RegExp(
    r'pronto|salv|atualizad|copiad|enviad|sucesso|confirmad|obrigad',
  ).hasMatch(t)) {
    return VvSnackKind.success;
  }
  return VvSnackKind.attention;
}
