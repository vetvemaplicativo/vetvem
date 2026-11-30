import '../../widgets/vv_snack.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/vv2/vv_icons.dart';
import 'package:http/http.dart' as http;
import '../../theme/app_theme.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/vv_sheet.dart';
import '../profile/profile_controller.dart';

const _amber = Color(0xFFF59E0B);
const _amberDark = Color(0xFFB45309);
const _respondUrl =
    'https://southamerica-east1-vetvem-18bf4.cloudfunctions.net/respondToProposal';

/// Responde às sugestões de horário do profissional (função respondToProposal).
/// choice: 0..2 = horário escolhido, 'none' = prefere ver outros profissionais (se não houver, estorno),
/// 'cancel' = cancelar a consulta (estorno total).
/// Retorna null se deu certo, ou a mensagem de erro.
/// true quando o último "nenhum serve" abriu a escolha de outros profissionais.
bool proposalRelocated = false;

Future<String?> respondToProposal(String appointmentId, Object choice) async {
  proposalRelocated = false;
  try {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) return 'Faça login novamente.';
    final res = await http
        .post(
          Uri.parse(_respondUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'appointmentId': appointmentId, 'choice': choice}),
        )
        .timeout(const Duration(seconds: 25));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200 && body['ok'] == true) {
      proposalRelocated = body['relocation'] == true;
      return null;
    }
    return (body['error'] ?? 'Não foi possível responder. Tente novamente.').toString();
  } catch (_) {
    return 'Sem conexão. Verifique a internet e tente novamente.';
  }
}

/// Cartão "o profissional sugeriu outros horários": o tutor toca num horário
/// para confirmar a consulta, ou em "Nenhum serve" para ser estornado.
class ProposalCard extends StatefulWidget {
  final ConsultationHistory item;
  const ProposalCard({super.key, required this.item});

  @override
  State<ProposalCard> createState() => _ProposalCardState();
}

class _ProposalCardState extends State<ProposalCard> {
  bool _busy = false;

  String get _deadline {
    final ms = widget.item.proposalDeadline;
    if (ms == null) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)} às ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _answer(
    Object choice, {
    required VvFn icon,
    required Color color,
    required String title,
    required String highlight,
    required String message,
    required String confirmLabel,
    required String okTitle,
    required String okMsg,
  }) async {
    final ok = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ConfirmSheet(
        icon: icon,
        color: color,
        title: title,
        highlight: highlight,
        message: message,
        confirmLabel: confirmLabel,
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    final err = await respondToProposal(widget.item.id, choice);
    if (!mounted) return;
    setState(() => _busy = false);
    final relocated = err == null && choice == 'none' && proposalRelocated;
    vvSnack(
      err == null ? (relocated ? 'Escolha outro profissional' : okTitle) : 'Não foi possível',
      err ?? (relocated ? 'Veja quem atende no mesmo dia e horário.' : okMsg),
      snackPosition: SnackPosition.TOP,
      backgroundColor: err == null ? const Color(0xFF22C55E) : AppColors.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _amber.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🗓️ ${item.vetName} sugeriu novos horários',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: _amberDark)),
          const SizedBox(height: 6),
          Text(
            'Você pediu ${item.date} às ${item.time}. Escolha uma opção'
            '${_deadline.isNotEmpty ? ' até $_deadline' : ''}. '
            'Se nenhuma servir, o valor é devolvido.',
            style: const TextStyle(fontSize: 12, height: 1.4, color: _amberDark),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < item.proposals.length; i++) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _answer(
                          i,
                          icon: VvFn.calendarCheck,
                          color: const Color(0xFF22C55E),
                          title: 'Confirmar este horário?',
                          highlight:
                              '${item.proposals[i]['date']} às ${item.proposals[i]['time']}',
                          message:
                              'Consulta com ${item.vetName}. Ao confirmar, o horário fica reservado para você.',
                          confirmLabel: 'Confirmar consulta',
                          okTitle: 'Consulta confirmada!',
                          okMsg:
                              'Horário confirmado: ${item.proposals[i]['date']} às ${item.proposals[i]['time']}.',
                        ),
                icon: const VvIcon(VvFn.calendarCheck, size: 20),
                label: Text(
                    '${item.proposals[i]['date']} às ${item.proposals[i]['time']}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          // Quero ver outros profissionais (mesmo dia e horário)
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _answer(
                        'none',
                        icon: VvFn.otherVets,
                        color: AppColors.primary,
                        title: 'Quer ver outros profissionais?',
                        highlight: 'Mesmo dia e horário',
                        message:
                            'Vamos procurar outros profissionais para o mesmo dia e horário que você pediu. Se não houver nenhum, o pedido é encerrado e o valor devolvido.',
                        confirmLabel: 'Ver outros profissionais',
                        okTitle: 'Pedido encerrado',
                        okMsg: 'O valor será estornado automaticamente.',
                      ),
              icon: const VvIcon(VvFn.otherVets, size: 22),
              label: const Text('Quero ver outros profissionais',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.primary,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Prefiro cancelar a consulta (estorno total)
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _answer(
                        'cancel',
                        icon: VvFn.refund,
                        color: AppColors.error,
                        title: 'Cancelar a consulta?',
                        highlight: 'Estorno total',
                        message:
                            'A consulta será cancelada e o valor total devolvido automaticamente.',
                        confirmLabel: 'Cancelar a consulta',
                        okTitle: 'Consulta cancelada',
                        okMsg: 'O valor será estornado automaticamente.',
                      ),
              icon: const VvIcon(VvFn.close, size: 22),
              label: const Text('Prefiro cancelar a consulta',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.error,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.error, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text('O valor total será estornado.',
                style: TextStyle(fontSize: 11, color: _amberDark)),
          ),
        ],
      ),
    );
  }
}

/// Faixa no topo da tela inicial com os pedidos que aguardam a escolha do tutor.
class ProposalsBanner extends StatelessWidget {
  const ProposalsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = Get.find<ProfileController>();
    return Obx(() {
      final list = profile.recentConsultations.where((c) => c.awaitingProposal).toList();
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(children: [for (final c in list) ProposalCard(key: ValueKey(c.id), item: c)]);
    });
  }
}

/// Orientações do profissional (ex.: jejum) para a consulta confirmada.
class InstructionsCard extends StatelessWidget {
  final String text;
  const InstructionsCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📋 Orientações do veterinário',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _amberDark)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: _amberDark)),
        ],
      ),
    );
  }
}

/// Folha de confirmação (padrão VvSheet): título, mensagem, destaque em
/// cartão creme e ações em pílula.
class ConfirmSheet extends StatelessWidget {
  final VvFn icon;
  final Color color;
  final String title, highlight, message, confirmLabel;
  // Ação secundária opcional (ex.: "Cancelar e pedir estorno"): fecha a folha com 'extra'.
  final String? extraLabel;
  final Color? extraColor;
  const ConfirmSheet({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.highlight,
    required this.message,
    required this.confirmLabel,
    this.extraLabel,
    this.extraColor,
  });

  @override
  Widget build(BuildContext context) {
    final destructive = color == AppColors.error;
    final accent = destructive ? const Color(0xFF9B2C2C) : Vv2.primary;
    return VvSheet(
      title: title,
      subtitle: message,
      actions: [
        VvPillButton(
          label: confirmLabel,
          kind: destructive ? VvPillKind.danger : VvPillKind.primary,
          onTap: () => Navigator.of(context).pop(true),
        ),
        VvPillButton(
          label: 'Voltar',
          kind: VvPillKind.outlined,
          onTap: () => Navigator.of(context).pop(false),
        ),
        if (extraLabel != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop('extra'),
            child: Text(extraLabel!,
                textAlign: TextAlign.center,
                style: Vv2.t(14, 20, 700,
                    color: extraColor == null ||
                            extraColor == AppColors.error
                        ? const Color(0xFF9B2C2C)
                        : extraColor!)),
          ),
      ],
      children: [
        VvInfoCard(
          leading: VvIcon(icon, color: accent, size: 22),
          label: highlight,
          labelColor: accent,
        ),
      ],
    );
  }
}
