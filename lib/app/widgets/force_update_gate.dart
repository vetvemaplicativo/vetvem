import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';
import 'auth_widgets.dart';

/// Envolve o app inteiro (via `builder` do GetMaterialApp). Se o build
/// instalado estiver abaixo do mínimo definido em `config/{configDocId}`
/// (Firestore), trava a tela inteira com um aviso não-dispensável até o
/// usuário atualizar. Usado pra forçar migração de versões com bugs sérios
/// (ex.: fluxo de pagamento antigo) em vez de depender do usuário atualizar
/// por conta própria — a Play Store/App Store não fazem isso sozinhas.
///
/// Documento esperado em `config/{configDocId}`:
///   minBuildAndroid: 17
///   minBuildIOS: 21
///   playStoreUrl: "https://play.google.com/store/apps/details?id=..."
///   appStoreUrl: "https://apps.apple.com/app/id..."
///   updateMessage: "texto customizado (opcional)"
///
/// Falha ao checar (offline, doc ausente, etc.) NUNCA bloqueia o app —
/// só bloqueia quando a checagem confirma positivamente que está desatualizado.
class ForceUpdateGate extends StatefulWidget {
  final Widget child;
  final String configDocId;
  const ForceUpdateGate({
    super.key,
    required this.child,
    required this.configDocId,
  });

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate> {
  Map<String, String>? _block;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(info.buildNumber) ?? 0;

      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc(widget.configDocId)
          .get();
      if (!doc.exists) return;
      final d = doc.data()!;

      final minBuild =
          (Platform.isIOS ? d['minBuildIOS'] : d['minBuildAndroid']) as num?;
      if (minBuild == null || currentBuild >= minBuild.toInt()) return;

      if (!mounted) return;
      setState(() {
        _block = {
          'message': (d['updateMessage'] as String?)?.trim().isNotEmpty == true
              ? d['updateMessage'] as String
              : 'Uma atualização importante está disponível. '
                    'Atualize para continuar usando o app.',
          'url':
              (Platform.isIOS ? d['appStoreUrl'] : d['playStoreUrl'])
                  as String? ??
              '',
        };
      });
    } catch (_) {
      // Nunca bloqueia por falha de checagem (sem internet, doc ausente...).
    }
  }

  @override
  Widget build(BuildContext context) {
    final block = _block;
    if (block == null) return widget.child;

    return PopScope(
      canPop: false,
      child: Material(
        color: Vv2Pastel.cream,
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 360,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: Vv2.headerGradient),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Vv2.gutter),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: Vv2.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const VvIcon(
                          VvFn.appUpdate,
                          size: 36,
                          color: Vv2.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Vv2.gutter),
                        decoration: BoxDecoration(
                          color: Vv2.surface,
                          borderRadius: BorderRadius.circular(Vv2.rOverlay + 8),
                          border: Border.all(color: Vv2.pressedSurface),
                          boxShadow: Vv2.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Atualização necessária',
                                style: Vv2.t(24, 30, 700),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              block['message']!,
                              style: Vv2.t(
                                15,
                                22,
                                400,
                                color: Vv2.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            VvPillButton(
                              label: 'Atualizar agora',
                              arrow: true,
                              onTap: block['url']!.isEmpty
                                  ? null
                                  : () => launchUrl(
                                      Uri.parse(block['url']!),
                                      mode: LaunchMode.externalApplication,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
