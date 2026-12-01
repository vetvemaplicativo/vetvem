import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../widgets/auth_widgets.dart';
import '../widgets/vv_sheet.dart';
import '../widgets/vv_snack.dart';

/// Consentimento para push de marketing ("Ofertas e novidades").
///
/// Padrão: DESLIGADO (Apple 4.5.4 / LGPD). Confirmações e lembretes de
/// consulta não dependem disto. Campanhas do console devem mirar o tópico
/// FCM [topic]; só quem aceitou fica inscrito.
class MarketingOptIn {
  static const topic = 'promocoes';
  static const _box = 'marketing_optin';

  static DocumentReference<Map<String, dynamic>>? _userDoc() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  /// Valor salvo na conta (false se nunca respondeu).
  static Future<bool> load() async {
    try {
      final snap = await _userDoc()?.get();
      return snap?.data()?['marketingOptIn'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Salva a escolha na conta e (des)inscreve o aparelho no tópico.
  static Future<void> set(bool value) async {
    final doc = _userDoc();
    if (doc == null) return;
    await doc.update({
      'marketingOptIn': value,
      'marketingOptInAt': FieldValue.serverTimestamp(),
    });
    await _applyTopic(value);
  }

  /// Reaplica o tópico conforme o valor salvo (login, reinstalação, troca
  /// de aparelho). Sem consentimento salvo, garante a desinscrição.
  static Future<void> syncTopic() async {
    if (_userDoc() == null) return;
    await _applyTopic(await load());
  }

  static Future<void> _applyTopic(bool on) async {
    try {
      if (on) {
        await FirebaseMessaging.instance.subscribeToTopic(topic);
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      }
    } catch (e) {
      debugPrint('MarketingOptIn tópico falhou: $e');
    }
  }

  /// Convite único, depois de uma consulta concluída. Quem já respondeu
  /// (sim ou "Agora não") não é perguntado de novo por 180 dias; quem disse
  /// sim nunca mais. Retorna true se o convite foi exibido.
  static Future<bool> maybePrompt() async {
    try {
      final doc = _userDoc();
      if (doc == null) return false;
      await GetStorage.init(_box);
      final box = GetStorage(_box);
      final now = DateTime.now().millisecondsSinceEpoch;
      final asked = box.read<int>('asked') ?? 0;
      if (now - asked < 180 * 24 * 3600 * 1000) return false;
      final data = (await doc.get()).data() ?? {};
      if (data['marketingOptIn'] == true) return false;
      final askedAt = data['marketingPromptAt'];
      if (askedAt is Timestamp &&
          now - askedAt.millisecondsSinceEpoch < 180 * 24 * 3600 * 1000) {
        box.write('asked', askedAt.millisecondsSinceEpoch);
        return false;
      }
      if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
        return false;
      }
      box.write('asked', now);
      doc.update({'marketingPromptAt': FieldValue.serverTimestamp()})
          .catchError((_) {});
      final yes = await Get.bottomSheet<bool>(
        VvSheet(
          title: 'Quer receber lembretes de vacina e ofertas para o seu pet?',
          subtitle:
              'Avisamos de campanhas de vacina, novidades e descontos. Você pode desligar quando quiser em Perfil > Notificações.',
          actions: [
            VvPillButton(
                label: 'Sim, quero receber',
                onTap: () => Get.back(result: true)),
            VvPillButton(
                label: 'Agora não',
                kind: VvPillKind.outlined,
                onTap: () => Get.back(result: false)),
          ],
        ),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
      if (yes == true) {
        await set(true);
        vvSnack('Pronto!', 'Você vai receber ofertas e novidades.',
            kind: VvSnackKind.success);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
