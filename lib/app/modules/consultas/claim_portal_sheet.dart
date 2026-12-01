import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/vv_sheet.dart';

const _cfBase = 'https://southamerica-east1-vetvem-18bf4.cloudfunctions.net';
const _secondaryAppName = 'portal_claim';

/// Traz para a conta do app as consultas CONCLUÍDAS feitas pelo site (portal).
/// O portal identifica o cliente pelo celular (SMS), então aqui o celular é confirmado de novo
/// num app Firebase secundário (para não trocar o login do app) e o servidor recebe os dois
/// tokens: o da conta do app e o do celular. Ver functions/claim_portal.js.
class ClaimPortalService {
  static Future<FirebaseAuth> _secondaryAuth() async {
    FirebaseApp app;
    try {
      app = Firebase.app(_secondaryAppName);
    } catch (_) {
      app = await Firebase.initializeApp(name: _secondaryAppName, options: Firebase.app().options);
    }
    return FirebaseAuth.instanceFor(app: app);
  }

  /// Envia o SMS. Retorna o verificationId; [onAutoCredential] é chamado se o Android ler o SMS sozinho.
  static Future<String> sendCode(String phoneE164, {required void Function(PhoneAuthCredential) onAutoCredential}) async {
    final auth = await _secondaryAuth();
    final done = Completer<String>();
    await auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoCredential,
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(e);
      },
      codeSent: (id, _) {
        if (!done.isCompleted) done.complete(id);
      },
      codeAutoRetrievalTimeout: (id) {
        if (!done.isCompleted) done.complete(id);
      },
    );
    return done.future;
  }

  /// Confirma o celular com [credential], chama o servidor e devolve quantas consultas foram trazidas.
  static Future<int> claim(PhoneAuthCredential credential) async {
    final main = FirebaseAuth.instance.currentUser;
    if (main == null) throw Exception('Faça login novamente.');
    final secondary = await _secondaryAuth();
    try {
      final cred = await secondary.signInWithCredential(credential);
      final phoneToken = await cred.user?.getIdToken(true);
      final appToken = await main.getIdToken(true);
      if (phoneToken == null || appToken == null) throw Exception('Não foi possível confirmar o celular.');
      final res = await http
          .post(
            Uri.parse('$_cfBase/claimPortalAppointments'),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $appToken'},
            body: jsonEncode({'phoneIdToken': phoneToken}),
          )
          .timeout(const Duration(seconds: 30));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && body['ok'] == true) return (body['moved'] as num?)?.toInt() ?? 0;
      throw Exception((body['error'] ?? 'Não foi possível trazer as consultas agora.').toString());
    } finally {
      try {
        await secondary.signOut();
      } catch (_) {}
    }
  }
}

/// Abre o fluxo em uma folha inferior.
Future<void> showClaimPortalSheet(BuildContext context) {
  return showVvSheet<void>(context, (_) => const _ClaimSheet());
}

/// Cartão que convida a trazer as consultas do site.
class ClaimPortalCard extends StatelessWidget {
  const ClaimPortalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: VvInfoCard(
        leading: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
              color: Vv2.pressedSurface, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: const VvIcon(VvFn.calendarCheck, color: Vv2.primary, size: 20),
        ),
        label: 'Já agendou pelo nosso site? Traga suas consultas para cá.',
        trailing: const VvIcon(VvFn.forward, color: Vv2.outline),
        onTap: () => showClaimPortalSheet(context),
      ),
    );
  }
}

enum _Step { phone, code, working, done }

class _ClaimSheet extends StatefulWidget {
  const _ClaimSheet();

  @override
  State<_ClaimSheet> createState() => _ClaimSheetState();
}

class _ClaimSheetState extends State<_ClaimSheet> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  _Step _step = _Step.phone;
  String _verificationId = '';
  String? _error;
  bool _sending = false;
  int _moved = 0;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String? _e164() {
    final d = _phone.text.replaceAll(RegExp(r'\D'), '');
    final local = d.startsWith('55') && d.length > 11 ? d.substring(2) : d;
    if (local.length != 10 && local.length != 11) return null;
    return '+55$local';
  }

  String _friendly(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-phone-number':
          return 'Número de celular inválido.';
        case 'too-many-requests':
          return 'Muitas tentativas. Aguarde alguns minutos e tente de novo.';
        case 'invalid-verification-code':
          return 'Código incorreto. Confira o SMS.';
        case 'session-expired':
        case 'code-expired':
          return 'O código expirou. Peça um novo.';
        case 'network-request-failed':
          return 'Sem conexão. Verifique a internet.';
      }
      return 'Não foi possível confirmar o celular. Tente novamente.';
    }
    final m = e.toString().replaceFirst('Exception: ', '');
    return m.isEmpty ? 'Não foi possível concluir. Tente novamente.' : m;
  }

  Future<void> _send() async {
    final phone = _e164();
    if (phone == null) {
      setState(() => _error = 'Informe o celular com DDD.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final id = await ClaimPortalService.sendCode(phone, onAutoCredential: (cred) {
        if (mounted && _step == _Step.code) _finish(cred);
      });
      if (!mounted) return;
      setState(() {
        _verificationId = id;
        _step = _Step.code;
        _sending = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _friendly(e);
          _sending = false;
        });
      }
    }
  }

  Future<void> _confirm() async {
    final code = _code.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Digite os 6 números do SMS.');
      return;
    }
    await _finish(PhoneAuthProvider.credential(verificationId: _verificationId, smsCode: code));
  }

  Future<void> _finish(PhoneAuthCredential cred) async {
    setState(() {
      _step = _Step.working;
      _error = null;
    });
    try {
      final n = await ClaimPortalService.claim(cred);
      if (!mounted) return;
      setState(() {
        _moved = n;
        _step = _Step.done;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _friendly(e);
          _step = _Step.code;
        });
      }
    }
  }

  InputDecoration _dec(String label, String hint) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: '',
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: Vv2.t(13, 16, 600, color: Vv2.textSecondary),
      floatingLabelStyle: Vv2.t(13, 16, 600, color: Vv2.textSecondary),
      hintStyle: Vv2.t(16, 22, 400, color: Vv2.outline),
      filled: true,
      fillColor: Vv2Pastel.cream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: b(Vv2.onPrimaryContainer.withValues(alpha: 0.55)),
      enabledBorder: b(Vv2.onPrimaryContainer.withValues(alpha: 0.55)),
      focusedBorder: b(Vv2.primary, 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final err = _error == null
        ? <Widget>[]
        : [
            Semantics(
              liveRegion: true,
              child: Text(_error!,
                  style: Vv2.t(13, 18, 600, color: const Color(0xFF9B2C2C))),
            )
          ];
    final textField = Vv2.t(16, 22, 500, color: Vv2.text);

    switch (_step) {
      case _Step.phone:
        return VvSheet(
          title: 'Trazer consultas do site',
          subtitle:
              'Informe o celular que você usou para agendar pelo site. Vamos enviar um SMS para confirmar que ele é seu. '
              'Só as consultas já concluídas, com o prontuário, vêm para o app.',
          actions: [
            VvPillButton(
              label: _sending ? 'Enviando…' : 'Enviar código por SMS',
              loading: _sending,
              onTap: _sending ? null : _send,
            ),
          ],
          children: [
            TextField(
              controller: _phone,
              style: textField,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9()\-\s+]'))],
              decoration: _dec('Celular com DDD', '(11) 91234-5678'),
            ),
            ...err,
          ],
        );
      case _Step.code:
        return VvSheet(
          title: 'Digite o código',
          subtitle: 'Enviamos um SMS para ${_phone.text.trim()}.',
          actions: [
            VvPillButton(label: 'Confirmar e trazer consultas', onTap: _confirm),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, Vv2.tapMin)),
              onPressed: () => setState(() {
                _step = _Step.phone;
                _error = null;
                _code.clear();
              }),
              child: Text('Trocar o número',
                  style: Vv2.t(15, 20, 700, color: Vv2.primary)),
            ),
          ],
          children: [
            TextField(
              controller: _code,
              style: textField,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _dec('Código de 6 números', '000000'),
            ),
            ...err,
          ],
        );
      case _Step.working:
        return VvSheet(
          title: 'Trazer consultas do site',
          children: [
            const SizedBox(height: 12),
            const Center(child: CircularProgressIndicator(color: Vv2.primary)),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text('Trazendo as suas consultas…',
                  textAlign: TextAlign.center,
                  style: Vv2.t(14, 20, 500, color: Vv2.textSecondary)),
            ),
            const SizedBox(height: 12),
          ],
        );
      case _Step.done:
        return VvSheet(
          title: _moved > 0 ? 'Pronto! 🐾' : 'Nada por aqui',
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: _moved > 0 ? Vv2.successBg : Vv2.pressedSurface,
                shape: BoxShape.circle),
            alignment: Alignment.center,
            child: VvIcon(_moved > 0 ? VvFn.success : VvFn.emptySearch,
                color: _moved > 0 ? Vv2.successFg : Vv2.primary, size: 24),
          ),
          subtitle: _moved > 0
              ? (_moved == 1
                  ? 'Trouxemos 1 consulta para a sua conta. Ela já aparece em Minhas Consultas.'
                  : 'Trouxemos $_moved consultas para a sua conta. Elas já aparecem em Minhas Consultas.')
              : 'Não encontramos consultas concluídas para esse celular. Confira se é o mesmo número usado no agendamento pelo site. '
                  'Consultas ainda não concluídas continuam sendo acompanhadas por e-mail.',
          actions: [
            VvPillButton(label: 'Fechar', onTap: () => Navigator.of(context).pop()),
          ],
        );
    }
  }
}
