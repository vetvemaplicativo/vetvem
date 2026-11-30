import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../widgets/auth_widgets.dart';
import '../../utils/input_formatters.dart';

/// Gate do login: o celular (WhatsApp) é obrigatório. Cadastro por e-mail já pede;
/// contas criadas com Google/Apple e contas antigas passam por aqui e só seguem
/// depois de informar o número.
class PhoneGate extends StatefulWidget {
  const PhoneGate({super.key});

  static bool _valid(dynamic phone) =>
      phone is String && phone.replaceAll(RegExp(r'\D'), '').length >= 10;

  /// Retorna true se a conta já tem celular (ou se acabou de informar).
  /// Retorna false se a pessoa preferiu sair.
  static Future<bool> ensure() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (_valid(doc.data()?['phone'])) return true;
    } catch (_) {
      return true; // sem rede: não bloqueia; o gate roda de novo no próximo acesso
    }
    return await Get.to<bool>(
          () => const PhoneGate(),
          fullscreenDialog: true,
        ) ??
        false;
  }

  @override
  State<PhoneGate> createState() => _PhoneGateState();
}

class _PhoneGateState extends State<PhoneGate> {
  final _ctrl = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'phone': _ctrl.text.trim(),
      }, SetOptions(merge: true));
      Get.back(result: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error =
              'Não foi possível salvar. Verifique a internet e tente novamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Vv2Pastel.cream,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Vv2.gutter,
              48,
              Vv2.gutter,
              Vv2.gutter,
            ),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Vv2.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const VvIcon(
                      VvFn.phone,
                      size: 28,
                      color: Vv2.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      'Qual é o seu celular?',
                      style: Vv2.t(26, 32, 700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Usamos seu número (WhatsApp) para avisar sobre o agendamento '
                    'e falar com você se algo mudar na consulta.',
                    style: Vv2.t(15, 22, 400, color: Vv2.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _ctrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [PhoneInputFormatter()],
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Celular (WhatsApp)',
                    ),
                    validator: (v) {
                      final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (d.isEmpty) return 'Informe seu celular';
                      if (d.length < 10) return 'Número inválido';
                      return null;
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: Vv2.t(14, 20, 600, color: const Color(0xFF9B2C2C)),
                    ),
                  ],
                  const SizedBox(height: 24),
                  VvPillButton(
                    label: 'Continuar',
                    arrow: true,
                    loading: _saving,
                    onTap: _saving ? null : _save,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _saving ? null : () => Get.back(result: false),
                      child: const Text('Sair da conta'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
