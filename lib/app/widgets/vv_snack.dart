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
  final ctx = Get.context;
  final insets = ctx == null ? 0.0 : MediaQuery.viewInsetsOf(ctx).bottom;
  final safe = ctx == null ? 0.0 : MediaQuery.paddingOf(ctx).bottom;
  // Acima do teclado quando aberto; senão acima da barra de navegação fixa.
  final bottom = insets > 0 ? insets + 12 : safe + Vv2.navMin + 24;

  final (bg, fg, iconBg, iconData) = switch (k) {
    VvSnackKind.success => (
      const Color(0xFFE3F0E2),
      Vv2.successFg,
      Vv2.successFg,
      Icons.check_rounded,
    ),
    VvSnackKind.error => (
      const Color(0xFFF8E1E1),
      const Color(0xFF7A1F1F),
      const Color(0xFF7A1F1F),
      Icons.close_rounded,
    ),
    VvSnackKind.attention => (
      const Color(0xFFFFF0CC),
      const Color(0xFF5A3A00),
      const Color(0xFF5A3A00),
      Icons.priority_high_rounded,
    ),
  };

  if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
  Get.showSnackbar(
    GetSnackBar(
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bg,
      borderRadius: Vv2.rCard,
      margin: EdgeInsets.fromLTRB(Vv2.gutter, 0, Vv2.gutter, bottom),
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      duration: duration ?? const Duration(seconds: 3),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      boxShadows: Vv2.cardShadow,
      icon: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(iconData, size: 17, color: Colors.white),
        ),
      ),
      titleText: title.isEmpty
          ? null
          : ExcludeSemantics(
              child: Text(title, style: Vv2.t(15, 20, 700, color: fg)),
            ),
      // Anúncio único ao leitor de tela: título + mensagem numa região viva.
      messageText: Semantics(
        liveRegion: true,
        label: title.isEmpty ? message : '$title. $message',
        child: ExcludeSemantics(
          child: Text(message, style: Vv2.t(13.5, 19, 500, color: fg)),
        ),
      ),
    ),
  );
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
