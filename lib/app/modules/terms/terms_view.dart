import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/vv_header.dart';
import 'terms_content.dart';

/// Tela de Termos de Uso.
/// - readOnly: consulta pelo perfil (sem checkbox/botões)
/// - onAccept: chamado após o aceite (o registro no Firestore é feito por
///   [TermsView.recordAcceptance], chame-a no fluxo apropriado)
class TermsView extends StatefulWidget {
  final bool readOnly;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const TermsView({
    super.key,
    this.readOnly = false,
    this.onAccept,
    this.onDecline,
  });

  /// Grava o aceite no doc do usuário logado (merge — serve para doc novo ou
  /// conta antiga passando pelo gate do login).
  static Future<void> recordAcceptance() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'termos_aceitos': true,
      'termos_aceitos_em': FieldValue.serverTimestamp(),
      'termos_versao': termsVersion,
    }, SetOptions(merge: true));
  }

  /// Gate do login: se a conta ainda não aceitou os termos, mostra a tela.
  /// Retorna true se o acesso pode prosseguir.
  static Future<bool> ensureAccepted() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final d = doc.data();
      // Só libera se aceitou a versão VIGENTE: ao publicar novos termos
      // (termsVersion), contas antigas voltam a ver a tela uma única vez.
      if (d?['termos_aceitos'] == true && d?['termos_versao'] == termsVersion) {
        return true;
      }
    } catch (_) {
      return true; // sem rede: não bloqueia; o gate roda de novo no próximo login
    }
    final accepted =
        await Get.to<bool>(
          () => TermsView(
            onAccept: () => Get.back(result: true),
            onDecline: () => Get.back(result: false),
          ),
          fullscreenDialog: true,
        ) ??
        false;
    if (accepted) await recordAcceptance();
    return accepted;
  }

  @override
  State<TermsView> createState() => _TermsViewState();
}

class _TermsViewState extends State<TermsView> {
  final _scroll = ScrollController();
  bool _reachedEnd = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (!_reachedEnd &&
          _scroll.position.pixels >= _scroll.position.maxScrollExtent - 24) {
        setState(() => _reachedEnd = true);
      }
    });
    // Texto menor que a tela: libera direto
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.position.maxScrollExtent <= 0) {
        setState(() => _reachedEnd = true);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Vv2Pastel.cream,
      body: Column(
        children: [
          VvGradientHeader(
            title: 'Termos de Uso',
            onBack: widget.readOnly ? () => Get.back() : null,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Vv2.gutter, 16, Vv2.gutter, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: Vv2.surface,
                  borderRadius: BorderRadius.circular(Vv2.rCard),
                  border: Border.all(color: Vv2.pressedSurface),
                ),
                clipBehavior: Clip.antiAlias,
                child: Scrollbar(
                  controller: _scroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(Vv2.gutter),
                    child: Text(termsText, style: Vv2.t(14, 22, 400)),
                  ),
                ),
              ),
            ),
          ),
          if (widget.readOnly)
            SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
          if (!widget.readOnly)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Vv2.gutter,
                12,
                Vv2.gutter,
                12,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_reachedEnd)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Role até o final do texto para habilitar o aceite',
                          style: Vv2.t(13, 18, 400, color: Vv2.textSecondary),
                        ),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(Vv2.rControl),
                      onTap: _reachedEnd
                          ? () => setState(() => _checked = !_checked)
                          : null,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: Vv2.tapMin,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _checked,
                              onChanged: _reachedEnd
                                  ? (v) => setState(() => _checked = v ?? false)
                                  : null,
                            ),
                            Expanded(
                              child: Text(
                                'Li e aceito os Termos de Uso e a Política de Privacidade',
                                style: Vv2.t(
                                  14,
                                  20,
                                  400,
                                  color: _reachedEnd
                                      ? Vv2.text
                                      : Vv2.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    VvPillButton(
                      label: 'Concordar e continuar',
                      onTap: _checked ? widget.onAccept : null,
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: widget.onDecline ?? () => Get.back(),
                      child: Text(
                        'Recusar',
                        style: Vv2.t(15, 20, 700, color: Vv2.onBrand),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
