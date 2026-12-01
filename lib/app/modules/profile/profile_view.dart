import '../../widgets/vv_month_year_picker.dart';
import '../../widgets/vv_snack.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../routes/app_routes.dart';
import '../../services/cep_service.dart';
import '../../services/marketing_optin.dart';
import '../../theme/app_theme.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/vv_sheet.dart';
import '../consultas/consulta_status.dart';
import '../consultas/consultas_view.dart' show ConsultaPetAvatar;

import '../terms/terms_view.dart';
import 'profile_controller.dart';

const _kRed = Color(0xFF8C1D18);

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Vv2Pastel.cream,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(gradient: Vv2.headerGradient),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Vv2.gutter,
                    20,
                    Vv2.gutter,
                    56,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text('Perfil', style: Vv2.t(28, 34, 700)),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Vv2.gutter),
                child: _buildHeader(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Vv2.gutter, 0, Vv2.gutter, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -16),
                    child: _sectionTitle('Meus Pets'),
                  ),
                  Obx(
                    () => Column(
                      children: [
                        ...controller.pets.map(
                          (p) => _PetCard(pet: p, controller: controller),
                        ),
                        _AddPetCard(controller: controller),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(child: _sectionTitle('Últimas consultas')),
                      TextButton(
                        onPressed: () => _showFullHistory(context),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, Vv2.tapMin),
                        ),
                        child: Text(
                          'Ver tudo',
                          style: Vv2.t(15, 20, 700, color: Vv2.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Column(
                      children: controller.recentConsultations
                          .take(3)
                          .map((c) => _ConsultationCard(item: c))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _sectionTitle('Configurações'),
                  const SizedBox(height: 12),
                  _SettingsList(controller: controller),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => _showLogoutDialog(context),
                    icon: const VvIcon(VvFn.logout, color: _kRed, size: 20),
                    label: Text(
                      'Sair da conta',
                      style: Vv2.t(16, 22, 700, color: _kRed),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Vv2.surface,
                      minimumSize: const Size.fromHeight(Vv2.buttonMin),
                      shape: const StadiumBorder(),
                      side: const BorderSide(color: _kRed),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () => _showDeleteAccountDialog(context),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, Vv2.tapMin),
                      ),
                      child: Text(
                        'Encerrar conta',
                        style: Vv2.t(
                          14,
                          20,
                          600,
                          color: Vv2.textSecondary,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'VetVem v1.0.0',
                      style: Vv2.t(13, 18, 400, color: Vv2.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) =>
      Semantics(header: true, child: Text(title, style: Vv2.t(20, 26, 700)));

  // ── Cartão do perfil ──────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: Vv2.cardShadow,
      ),
      child: Obx(() {
        final name = controller.userName.value.trim();
        final initials = name.isEmpty
            ? '?'
            : name
                  .split(' ')
                  .where((e) => e.isNotEmpty)
                  .take(2)
                  .map((e) => e[0].toUpperCase())
                  .join();
        final avatar = Semantics(
          button: true,
          label: 'Trocar foto do perfil',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _showPhotoOptions(context),
            child: Stack(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Vv2.pressedSurface,
                  ),
                  child: controller.userPhotoUrl.value.isEmpty
                      ? Center(
                          child: Text(
                            initials,
                            style: Vv2.t(
                              26,
                              32,
                              700,
                              color: Vv2.onPrimaryContainer,
                            ),
                          ),
                        )
                      : ClipOval(
                          child: _profileImage(
                            controller.userPhotoUrl.value,
                            76,
                          ),
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Vv2.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: Vv2.primary, width: 2),
                    ),
                    padding: controller.isUploadingPhoto.value
                        ? const EdgeInsets.all(6)
                        : null,
                    child: controller.isUploadingPhoto.value
                        ? const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Vv2.primary,
                          )
                        : const VvIcon(
                            VvFn.camera,
                            size: 15,
                            color: Vv2.primary,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                avatar,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.userName.value,
                        style: Vv2.t(20, 26, 700),
                      ),
                      if (controller.userEmail.value.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          controller.userEmail.value,
                          style: Vv2.t(14, 20, 400, color: Vv2.textSecondary),
                        ),
                      ],
                      if (controller.userPhone.value.isNotEmpty)
                        Text(
                          controller.userPhone.value,
                          style: Vv2.t(14, 20, 400, color: Vv2.textSecondary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => _showEditProfile(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Vv2.primary, width: 1.5),
                foregroundColor: Vv2.primary,
                minimumSize: const Size.fromHeight(Vv2.tapMin),
                shape: const StadiumBorder(),
              ),
              icon: const VvIcon(VvFn.edit, size: 18),
              label: Text(
                'Editar perfil',
                style: Vv2.t(15, 20, 700, color: Vv2.primary),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ── Editar perfil ─────────────────────────────────────────────────

  void _showEditProfile(BuildContext context) {
    final nameCtrl = TextEditingController(text: controller.userName.value);
    final emailCtrl = TextEditingController(text: controller.userEmail.value);
    final phoneCtrl = TextEditingController(text: controller.userPhone.value);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BottomSheet(
        title: 'Editar perfil',
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                prefixIcon: VvIcon(VvFn.user),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: VvIcon(VvFn.email),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [_PhoneMaskFormatter()],
              decoration: const InputDecoration(
                labelText: 'Celular',
                hintText: '(21) 9 9999-9999',
                prefixIcon: VvIcon(VvFn.phone),
              ),
            ),
            const SizedBox(height: 24),
            VvPillButton(
              label: 'Salvar alterações',
              onTap: () async {
                await controller.updateProfile(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                );
                Get.back();
                _showSuccess('Perfil atualizado!');
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Histórico completo ────────────────────────────────────────────

  void _showFullHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Vv2.rOverlay),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Vv2.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Vv2.gutter),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Histórico de consultas',
                    style: Vv2.t(22, 28, 700),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(
                      Vv2.gutter,
                      0,
                      Vv2.gutter,
                      Vv2.gutter,
                    ),
                    itemCount: controller.recentConsultations.length,
                    itemBuilder: (_, i) => _ConsultationCard(
                      item: controller.recentConsultations[i],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Logout ────────────────────────────────────────────────────────

  Future<void> _showLogoutDialog(BuildContext context) async {
    final ok = await vvConfirm(
      context,
      title: 'Sair da conta',
      message: 'Tem certeza que deseja sair?',
      confirmLabel: 'Sair',
      cancelLabel: 'Cancelar',
    );
    if (ok) controller.logout();
  }

  // ── Encerrar conta (LGPD / Apple 5.1.1(v)) ───────────────────────────

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final ok = await vvConfirm(
      context,
      title: 'Encerrar conta',
      message:
          'Isso vai apagar seus dados pessoais e cancelar consultas em '
          'aberto (com estorno, se já pagas). Consultas já concluídas ficam '
          'guardadas de forma anônima só pelo prazo exigido por lei fiscal. '
          'Essa ação não pode ser desfeita.\n\nTem certeza que deseja continuar?',
      confirmLabel: 'Continuar',
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    if (ok && context.mounted) _confirmDeleteAccount(context);
  }

  // Segunda confirmação (ação destrutiva e irreversível) antes de chamar a
  // Cloud Function de verdade.
  void _confirmDeleteAccount(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => VvSheet(
        title: 'Tem certeza mesmo?',
        subtitle:
            'Sua conta será encerrada definitivamente e você será desconectado.',
        actions: [
          Obx(
            () => VvPillButton(
              label: 'Encerrar conta',
              kind: VvPillKind.danger,
              loading: controller.isDeletingAccount.value,
              onTap: controller.isDeletingAccount.value
                  ? null
                  : () async {
                      final ok = await controller.deleteAccount();
                      if (!ok && ctx.mounted) Navigator.of(ctx).pop();
                    },
            ),
          ),
          Obx(
            () => VvPillButton(
              label: 'Cancelar',
              kind: VvPillKind.outlined,
              onTap: controller.isDeletingAccount.value
                  ? null
                  : () => Navigator.of(ctx).pop(),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String msg) => vvSnack(
    'Pronto!',
    msg,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: AppColors.success,
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    duration: const Duration(seconds: 2),
    icon: const VvIcon(VvFn.success, color: Colors.white),
  );

  // ignore: unused_element
  void _showComingSoon(String feature) => vvSnack(
    'Em breve',
    '$feature estará disponível em breve.',
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    duration: const Duration(seconds: 2),
  );

  void _showPhotoOptions(BuildContext context) {
    showVvSheet(
      context,
      (_) => VvSheet(
        title: 'Foto de perfil',
        children: [
          VvInfoCard(
            leading: const VvIcon(VvFn.camera, color: Vv2.primary),
            label: 'Tirar foto',
            value: 'Usar a câmera do dispositivo',
            onTap: () async {
              Get.back();
              await controller.pickAndUploadPhoto(camera: true);
            },
          ),
          VvInfoCard(
            leading: const VvIcon(VvFn.gallery, color: Vv2.primary),
            label: 'Escolher da galeria',
            value: 'Selecionar uma foto existente',
            onTap: () async {
              Get.back();
              await controller.pickAndUploadPhoto(camera: false);
            },
          ),
        ],
      ),
    );
  }
}

Widget _profileImage(String photoUrl, double size) {
  if (photoUrl.startsWith('data:image')) {
    final base64Str = photoUrl.split(',').last;
    final bytes = base64Decode(base64Str);
    return Image.memory(bytes, width: size, height: size, fit: BoxFit.cover);
  }
  return Image.network(photoUrl, width: size, height: size, fit: BoxFit.cover);
}

// ─── Pet Card ─────────────────────────────────────────────────────────────────

class _PetCard extends StatelessWidget {
  final PetProfile pet;
  final ProfileController controller;
  const _PetCard({required this.pet, required this.controller});

  @override
  Widget build(BuildContext context) {
    final speciesLabel = pet.species == 'cat'
        ? 'Gato'
        : pet.species == 'dog'
        ? 'Cão'
        : pet.species == 'bird'
        ? 'Ave'
        : 'Pet';
    final hasPhoto = pet.photoBase64.isNotEmpty;
    final sub = [
      if (pet.ageLabel.isNotEmpty) pet.ageLabel,
      if (pet.sex.isNotEmpty) pet.sex,
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 10),
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: Vv2.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Vv2.pressedSurface,
              shape: BoxShape.circle,
              image: hasPhoto
                  ? DecorationImage(
                      image: MemoryImage(
                        base64Decode(pet.photoBase64.split(',').last),
                      ),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: hasPhoto
                ? null
                : Center(
                    child: VvIcon.species(
                      pet.species,
                      speciesLabel,
                      size: 36,
                      color: Vv2.onPrimaryContainer,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name, style: Vv2.t(18, 24, 700)),
                if (pet.breed.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    pet.breed,
                    style: Vv2.t(14, 20, 500, color: Vv2.textSecondary),
                  ),
                ],
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: Vv2.t(14, 20, 400, color: Vv2.textSecondary),
                  ),
                if (pet.castrated) ...[
                  const SizedBox(height: 6),
                  const _MiniChip('Castrado', color: Vv2.successFg),
                ],
                TextButton.icon(
                  onPressed: () => _showPetConsultations(context, pet),
                  style: TextButton.styleFrom(
                    foregroundColor: Vv2.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, Vv2.tapMin),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  icon: const VvIcon(
                    VvFn.navConsults,
                    size: 18,
                    color: Vv2.primary,
                  ),
                  label: Text(
                    'Ver consultas',
                    style: Vv2.t(15, 20, 700, color: Vv2.primary),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Opções de ${pet.name}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const VvIcon(VvFn.more, color: Vv2.textSecondary, size: 24),
            onPressed: () => _showPetOptions(context),
          ),
        ],
      ),
    );
  }

  void _showPetConsultations(BuildContext context, PetProfile pet) {
    final consultations =
        controller.recentConsultations
            .where((c) => c.petName == pet.name && c.status == 'completed')
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, sc) => Container(
          decoration: const BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Vv2.rOverlay),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: Vv2.brand,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Vv2.gutter),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Consultas de ${pet.name}',
                      style: Vv2.t(22, 28, 700),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (consultations.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VvIcon(VvFn.calendar, size: 48, color: Vv2.outline),
                        const SizedBox(height: 12),
                        const Text(
                          'Nenhuma consulta concluída',
                          style: TextStyle(color: Vv2.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    controller: sc,
                    padding: const EdgeInsets.all(16),
                    itemCount: consultations.length,
                    itemBuilder: (_, i) {
                      final item = consultations[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: Vv2Pastel.cream,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Vv2.rControl),
                          side: const BorderSide(color: Vv2.pressedSurface),
                        ),
                        elevation: 0,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(Vv2.rControl),
                          onTap: item.prontuario != null
                              ? () {
                                  Get.back();
                                  Get.toNamed(
                                    Routes.prontuario,
                                    arguments: {'item': item},
                                  );
                                }
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.vetName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: Vv2.text,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.specialty,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Vv2.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.date,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Vv2.outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (item.prontuario != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Vv2.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Prontuário',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Vv2.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                else
                                  const VvIcon(
                                    VvFn.lock,
                                    size: 16,
                                    color: Vv2.outline,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPetOptions(BuildContext context) {
    showVvSheet(
      context,
      (_) => VvSheet(
        title: pet.name,
        children: [
          VvInfoCard(
            leading: const VvIcon(VvFn.edit, color: Vv2.primary),
            label: 'Editar informações',
            onTap: () {
              Get.back();
              _showEditPet(context);
            },
          ),
          VvInfoCard(
            leading: const VvIcon(VvFn.delete, color: _kRed),
            label: 'Remover pet',
            labelColor: _kRed,
            onTap: () {
              Get.back();
              _confirmRemove(context);
            },
          ),
        ],
      ),
    );
  }

  void _showEditPet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditPetSheet(pet: pet, controller: controller),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final ok = await vvConfirm(
      context,
      title: 'Remover ${pet.name}',
      message: 'Tem certeza que deseja remover ${pet.name} da sua conta?',
      confirmLabel: 'Remover',
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    if (ok) controller.removePet(pet);
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;
  const _MiniChip(this.label, {this.color = Vv2.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color == Vv2.successFg
            ? Vv2.successBg
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Vv2.rPill),
      ),
      child: Text(label, style: Vv2.t(13, 18, 700, color: color)),
    );
  }
}

// ─── Edit Pet Sheet ───────────────────────────────────────────────────────────

class _EditPetSheet extends StatefulWidget {
  final PetProfile pet;
  final ProfileController controller;
  const _EditPetSheet({required this.pet, required this.controller});

  @override
  State<_EditPetSheet> createState() => _EditPetSheetState();
}

class _EditPetSheetState extends State<_EditPetSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _breedCtrl;
  late String _photoBase64;
  bool _pickingPhoto = false;
  int? _birthYear;
  int? _birthMonth;

  static const _months = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.pet.name);
    _breedCtrl = TextEditingController(text: widget.pet.breed);
    _photoBase64 = widget.pet.photoBase64;
    _birthYear = widget.pet.birthYear;
    _birthMonth = widget.pet.birthMonth;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    super.dispose();
  }

  String _calcAge(int year, int month) {
    final now = DateTime.now();
    int months = (now.year - year) * 12 + (now.month - month);
    if (months < 0) months = 0;
    final years = months ~/ 12;
    final rem = months % 12;
    if (years == 0) return '$months ${months == 1 ? 'mês' : 'meses'}';
    if (rem == 0) return '$years ${years == 1 ? 'ano' : 'anos'}';
    return '$years ${years == 1 ? 'ano' : 'anos'} e $rem ${rem == 1 ? 'mês' : 'meses'}';
  }

  Future<void> _pickBirthDate() async {
    final r = await showVvMonthYearPicker(
      context,
      year: _birthYear,
      month: _birthMonth,
    );
    if (r == null || !mounted) return;
    setState(() {
      _birthYear = r.$1;
      _birthMonth = r.$2;
    });
  }

  Future<void> _pickPhoto() async {
    setState(() => _pickingPhoto = true);
    final photo = await widget.controller.pickPetPhoto();
    setState(() {
      if (photo.isNotEmpty) _photoBase64 = photo;
      _pickingPhoto = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final emoji = widget.pet.species == 'cat'
        ? '🐱'
        : widget.pet.species == 'dog'
        ? '🐶'
        : widget.pet.species == 'bird'
        ? '🐦'
        : '🐾';
    final hasPhoto = _photoBase64.isNotEmpty;

    return _BottomSheet(
      title: 'Editar ${widget.pet.name}',
      child: Column(
        children: [
          // Foto
          Center(
            child: GestureDetector(
              onTap: _pickingPhoto ? null : _pickPhoto,
              child: Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Vv2.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      image: hasPhoto
                          ? DecorationImage(
                              image: MemoryImage(
                                base64Decode(_photoBase64.split(',').last),
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: hasPhoto
                        ? null
                        : _pickingPhoto
                        ? const CircularProgressIndicator(strokeWidth: 2)
                        : Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Vv2.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const VvIcon(
                        VvFn.camera,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Toque para alterar a foto',
              style: TextStyle(fontSize: 11, color: Vv2.outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _breedCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Raça'),
          ),
          const SizedBox(height: 14),
          // Nascimento
          GestureDetector(
            onTap: _pickBirthDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Vv2Pastel.cream,
                border: Border.all(color: Vv2.pressedSurface),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const VvIcon(VvFn.birthDate, color: Vv2.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _birthYear != null && _birthMonth != null
                          ? '${_months[_birthMonth! - 1]} de $_birthYear'
                          : 'Mês e ano de nascimento',
                      style: TextStyle(
                        fontSize: 14,
                        color: _birthYear != null ? Vv2.text : Vv2.outline,
                      ),
                    ),
                  ),
                  if (_birthYear != null && _birthMonth != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Vv2.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _calcAge(_birthYear!, _birthMonth!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Vv2.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const VvIcon(VvFn.forward, color: Vv2.outline, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          VvPillButton(
            label: 'Salvar',
            onTap: () {
              widget.controller.updatePet(
                widget.pet,
                _nameCtrl.text.trim(),
                _breedCtrl.text.trim(),
                birthYear: _birthYear,
                birthMonth: _birthMonth,
                photoBase64: _photoBase64,
              );
              Get.back();
              vvSnack(
                'Pronto!',
                'Dados de ${_nameCtrl.text} atualizados.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.success,
                colorText: Colors.white,
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AddPetCard extends StatelessWidget {
  final ProfileController controller;
  const _AddPetCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Vv2.pressedSurface,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _showAddPet(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: Vv2.buttonMin),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const VvIcon(VvFn.add, color: Vv2.onPrimaryContainer, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Adicionar pet',
                  style: Vv2.t(16, 22, 700, color: Vv2.onPrimaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddPetSheet(controller: controller),
    );
  }
}

// ─── Add Pet Sheet (StatefulWidget — sem Obx) ────────────────────────────────

class _AddPetSheet extends StatefulWidget {
  final ProfileController controller;
  const _AddPetSheet({required this.controller});

  @override
  State<_AddPetSheet> createState() => _AddPetSheetState();
}

class _AddPetSheetState extends State<_AddPetSheet> {
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  String _species = 'dog';
  String _sex = 'Macho';
  bool _castrated = false;
  String _photoBase64 = '';
  bool _pickingPhoto = false;
  int? _birthYear;
  int? _birthMonth;

  static const _months = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    super.dispose();
  }

  String _calcAge(int year, int month) {
    final now = DateTime.now();
    int months = (now.year - year) * 12 + (now.month - month);
    if (months < 0) months = 0;
    final years = months ~/ 12;
    final rem = months % 12;
    if (years == 0) return '$months ${months == 1 ? 'mês' : 'meses'}';
    if (rem == 0) return '$years ${years == 1 ? 'ano' : 'anos'}';
    return '$years ${years == 1 ? 'ano' : 'anos'} e $rem ${rem == 1 ? 'mês' : 'meses'}';
  }

  Future<void> _pickBirthDate() async {
    final r = await showVvMonthYearPicker(
      context,
      year: _birthYear,
      month: _birthMonth,
    );
    if (r == null || !mounted) return;
    setState(() {
      _birthYear = r.$1;
      _birthMonth = r.$2;
    });
  }

  Future<void> _pickPhoto() async {
    setState(() => _pickingPhoto = true);
    final photo = await widget.controller.pickPetPhoto();
    setState(() {
      _photoBase64 = photo;
      _pickingPhoto = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheet(
      title: 'Novo pet',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto do pet
          Center(
            child: GestureDetector(
              onTap: _pickingPhoto ? null : _pickPhoto,
              child: Stack(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Vv2.primary.withValues(alpha: 0.08),
                      border: Border.all(
                        color: Vv2.primary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      image: _photoBase64.isNotEmpty
                          ? DecorationImage(
                              image: MemoryImage(
                                base64Decode(_photoBase64.split(',').last),
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _photoBase64.isEmpty
                        ? _pickingPhoto
                              ? const CircularProgressIndicator(strokeWidth: 2)
                              : const VvIcon(
                                  VvFn.petFallback,
                                  color: Vv2.primary,
                                  size: 36,
                                )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: Vv2.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const VvIcon(
                        VvFn.camera,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Foto do pet (opcional)',
              style: TextStyle(fontSize: 12, color: Vv2.outline),
            ),
          ),
          const SizedBox(height: 16),
          _Field(
            ctrl: _nameCtrl,
            label: 'Nome do pet',
            hint: 'Como ele se chama',
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          Text('Espécie', style: Vv2.t(15, 20, 700, color: Vv2.text)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in [
                ('dog', 'Cão'),
                ('cat', 'Gato'),
                ('bird', 'Ave'),
                ('other', 'Outro'),
              ])
                _ChoicePill(
                  label: s.$2,
                  selected: _species == s.$1,
                  leading: s.$1 == 'other'
                      ? null
                      : VvIcon.species(s.$1, s.$2,
                          size: 22, color: Vv2.primary),
                  onTap: () => setState(() => _species = s.$1),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _Field(
            ctrl: _breedCtrl,
            label: 'Raça',
            hint: 'Sem raça definida',
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _pickBirthDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Vv2Pastel.cream,
                border: Border.all(color: Vv2.pressedSurface),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const VvIcon(VvFn.birthDate, color: Vv2.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _birthYear != null && _birthMonth != null
                          ? '${_months[_birthMonth! - 1]} de $_birthYear'
                          : 'Mês e ano de nascimento',
                      style: TextStyle(
                        fontSize: 14,
                        color: _birthYear != null ? Vv2.text : Vv2.outline,
                      ),
                    ),
                  ),
                  if (_birthYear != null && _birthMonth != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Vv2.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _calcAge(_birthYear!, _birthMonth!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Vv2.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const VvIcon(VvFn.forward, color: Vv2.outline, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Sexo', style: Vv2.t(15, 20, 700, color: Vv2.text)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final sx in ['Macho', 'Fêmea']) ...[
                Expanded(
                  child: _ChoicePill(
                    label: sx,
                    selected: _sex == sx,
                    onTap: () => setState(() => _sex = sx),
                  ),
                ),
                if (sx == 'Macho') const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          MergeSemantics(
            child: InkWell(
              borderRadius: BorderRadius.circular(Vv2.rControl),
              onTap: () => setState(() => _castrated = !_castrated),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Vv2.tapMin),
                child: Row(
                  children: [
                    Checkbox(
                      value: _castrated,
                      activeColor: Vv2.primary,
                      side: const BorderSide(
                          color: Vv2.onPrimaryContainer, width: 1.5),
                      onChanged: (v) =>
                          setState(() => _castrated = v ?? false),
                    ),
                    Text('Castrado/a',
                        style: Vv2.t(15, 20, 600, color: Vv2.text)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          VvPillButton(
            label: 'Adicionar pet',
            onTap: () {
              if (_nameCtrl.text.trim().isEmpty) return;
              widget.controller.addPet(
                PetProfile(
                  name: _nameCtrl.text.trim(),
                  species: _species,
                  breed: _breedCtrl.text.trim().isEmpty
                      ? 'Sem raça definida'
                      : _breedCtrl.text.trim(),
                  birthYear: _birthYear,
                  birthMonth: _birthMonth,
                  sex: _sex,
                  castrated: _castrated,
                  photoBase64: _photoBase64,
                ),
              );
              Get.back();
              vvSnack(
                'Pronto!',
                '${_nameCtrl.text} adicionado com sucesso!',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.success,
                colorText: Colors.white,
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Consultation Card ────────────────────────────────────────────────────────

class _ConsultationCard extends StatelessWidget {
  final ConsultationHistory item;
  const _ConsultationCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final st = ConsultaStatus.of(item);
    final quando =
        '${item.date}${item.time.isNotEmpty ? ' · ${item.time}' : ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Get.toNamed(Routes.consultaDetail, arguments: item),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              children: [
                ConsultaPetAvatar(
                  photo: item.petPhotoBase64,
                  petCount: item.petCount,
                  species: item.petSpecies,
                  size: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.vetName, style: Vv2.t(16, 22, 700)),
                      Text(
                        item.petName.isNotEmpty
                            ? '${item.petName} · ${item.specialty}'
                            : item.specialty,
                        style: Vv2.t(14, 20, 400, color: Vv2.textSecondary),
                      ),
                      Text(
                        quando,
                        style: Vv2.t(14, 20, 600, color: Vv2.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      ConsultaStatusPill(st),
                    ],
                  ),
                ),
                const VvIcon(VvFn.forward, size: 20, color: Vv2.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Settings List ────────────────────────────────────────────────────────────

class _SettingsList extends StatelessWidget {
  final ProfileController controller;
  const _SettingsList({required this.controller});

  static const _items = [
    (VvFn.user, 'Editar perfil', 'edit'),
    (VvFn.notifications, 'Notificações', 'notifications'),
    (VvFn.location, 'Endereços salvos', 'addresses'),
    (VvFn.card, 'Métodos de pagamento', 'payment'),
    (VvFn.help, 'Ajuda e suporte', 'help'),
    (VvFn.privacy, 'Privacidade', 'privacy'),
    (VvFn.terms, 'Termos de Uso', 'terms'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: Vv2.cardShadow,
      ),
      child: Column(
        children: _items.indexed.map(((int, (VvFn, String, String)) e) {
          final (i, (icon, label, action)) = e;
          return Column(
            children: [
              InkWell(
                onTap: () {
                  switch (action) {
                    case 'edit':
                      _showEditProfile(context);
                    case 'notifications':
                      _showNotifications(context);
                    case 'addresses':
                      _showAddresses(context);
                    case 'payment':
                      _showPaymentMethods(context);
                    case 'help':
                      _showHelp(context);
                    case 'privacy':
                      _showPrivacy(context);
                    case 'terms':
                      Get.to(() => const TermsView(readOnly: true));
                  }
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Vv2.pressedSurface,
                          shape: BoxShape.circle,
                        ),
                        child: VvIcon(
                          icon,
                          color: Vv2.onPrimaryContainer,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Text(label, style: Vv2.t(16, 22, 600))),
                      const VvIcon(VvFn.forward, size: 20, color: Vv2.outline),
                    ],
                  ),
                ),
              ),
              if (i < _items.length - 1)
                const Divider(
                  height: 1,
                  indent: 68,
                  endIndent: 14,
                  color: Vv2.divider,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showEditProfile(BuildContext context) {
    final nameCtrl = TextEditingController(text: controller.userName.value);
    final emailCtrl = TextEditingController(text: controller.userEmail.value);
    final phoneCtrl = TextEditingController(text: controller.userPhone.value);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BottomSheet(
        title: 'Editar perfil',
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                prefixIcon: VvIcon(VvFn.user),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: VvIcon(VvFn.email),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [_PhoneMaskFormatter()],
              decoration: const InputDecoration(
                labelText: 'Celular',
                hintText: '(21) 9 9999-9999',
                prefixIcon: VvIcon(VvFn.phone),
              ),
            ),
            const SizedBox(height: 24),
            VvPillButton(
              label: 'Salvar alterações',
              onTap: () async {
                await controller.updateProfile(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                );
                Get.back();
                vvSnack(
                  'Pronto!',
                  'Perfil atualizado!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                  duration: const Duration(seconds: 2),
                  icon: const VvIcon(VvFn.success, color: Colors.white),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _BottomSheet(title: 'Notificações', child: _NotificationsSheet()),
    );
  }

  void _showAddresses(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AddressesSheet(controller: controller),
    );
  }

  void _showPaymentMethods(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PaymentMethodsSheet(controller: controller),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _BottomSheet(
        title: 'Ajuda e suporte',
        child: Column(
          children: [
            _HelpTile(
              icon: VvFn.email,
              title: 'Enviar e-mail',
              subtitle: 'suporte@vetvem.com.br',
              onTap: () async {
                final uri = Uri(
                  scheme: 'mailto',
                  path: 'suporte@vetvem.com.br',
                  queryParameters: {'subject': 'Suporte VetVem'},
                );
                await launchUrl(uri);
              },
            ),
            const SizedBox(height: 8),
            _HelpTile(
              icon: VvFn.faq,
              title: 'Perguntas frequentes',
              subtitle: 'Respostas para as dúvidas mais comuns',
              onTap: () {
                Get.back();
                _showFaq(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFaq(BuildContext context) {
    const faqs = [
      (
        'Como agendar uma consulta?',
        'Na tela "Buscar", escolha um veterinário e toque em "Agendar consulta". Selecione seu pet, data e horário, e confirme o pagamento.',
      ),
      (
        'Posso cancelar um agendamento?',
        'Sim. Na aba "Consultas", toque em "Cancelar" e fale com o suporte por e-mail. Cancelamentos depois do pagamento são analisados caso a caso. Se o profissional recusar ou não responder, o valor é estornado automaticamente.',
      ),
      (
        'Como cadastrar um pet?',
        'No seu Perfil, toque em "+ Adicionar pet" e preencha os dados do seu animal.',
      ),
      (
        'O veterinário vai até minha casa?',
        'Sim! O VetVem é um serviço de atendimento domiciliar. O profissional vai até o endereço informado no agendamento.',
      ),
      (
        'Como funciona o pagamento?',
        'Aceitamos Pix e cartão de crédito. O pagamento é feito ao solicitar o agendamento. O profissional tem até 3 horas para confirmar e, se recusar ou não responder, o valor é estornado automaticamente.',
      ),
      (
        'Posso avaliar o veterinário?',
        'Após a conclusão da consulta, você receberá uma notificação para avaliar o atendimento.',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scroll) => Container(
          decoration: const BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Vv2.rOverlay),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Vv2.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Vv2.gutter),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Perguntas frequentes',
                    style: Vv2.t(22, 28, 700),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(
                    Vv2.gutter,
                    0,
                    Vv2.gutter,
                    32,
                  ),
                  itemCount: faqs.length,
                  separatorBuilder: (context2, i2) => const SizedBox(height: 8),
                  itemBuilder: (context2, i) =>
                      _FaqItem(q: faqs[i].$1, a: faqs[i].$2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    const sections = [
      (
        'Coleta de dados',
        'Coletamos apenas os dados necessários para o funcionamento do app: nome, e-mail, telefone e localização aproximada para encontrar veterinários próximos.',
      ),
      (
        'Compartilhamento',
        'Seus dados são compartilhados apenas com o veterinário agendado, exclusivamente para fins do atendimento.',
      ),
      (
        'Exclusão de dados',
        'Você pode solicitar a exclusão da sua conta e de todos os dados a qualquer momento pelo suporte.',
      ),
    ];
    showVvSheet(
      context,
      (_) => VvSheet(
        title: 'Privacidade',
        children: [
          for (final (t, body) in sections) VvInfoCard(label: t, value: body),
        ],
      ),
    );
  }

  // ignore: unused_element
  void _showAddAddressForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddAddressSheet(controller: controller),
    );
  }

  // ignore: unused_element
  void _showAddCardForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCardSheet(controller: controller),
    );
  }
}

// ─── Add Address Sheet ────────────────────────────────────────────────────────

class AddAddressSheet extends StatefulWidget {
  final ProfileController controller;
  final SavedAddress? existing; // != null: editando um endereço salvo
  final void Function(SavedAddress saved)?
  onSaved; // ex.: selecionar o endereço no agendamento
  const AddAddressSheet({
    super.key,
    required this.controller,
    this.existing,
    this.onSaved,
  });
  @override
  State<AddAddressSheet> createState() => AddAddressSheetState();
}

class AddAddressSheetState extends State<AddAddressSheet> {
  final _cep = TextEditingController();
  final _street = TextEditingController();
  final _number = TextEditingController();
  final _complement = TextEditingController();
  final _neighborhood = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  String _label = 'Casa';
  bool _loadingCep = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _label = e.label;
      _cep.text = e.cep;
      _street.text = e.street;
      _number.text = e.number;
      _complement.text = e.complement;
      _neighborhood.text = e.neighborhood;
      _city.text = e.city;
      _state.text = e.state;
    }
  }

  Future<void> _lookupCep(String value) async {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return;
    setState(() => _loadingCep = true);
    try {
      final result = await lookupCep(digits);
      if (result == null) {
        vvSnack(
          'CEP não encontrado',
          'Verifique o CEP informado.',
          snackPosition: SnackPosition.TOP,
        );
        return;
      }
      setState(() {
        _street.text = result.street;
        _neighborhood.text = result.neighborhood;
        _city.text = result.city;
        _state.text = result.state;
      });
    } catch (_) {
      vvSnack(
        'Sem conexão',
        'Não foi possível buscar o CEP. Preencha o endereço manualmente.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      if (mounted) setState(() => _loadingCep = false);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _cep,
      _street,
      _number,
      _complement,
      _neighborhood,
      _city,
      _state,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VvSheet(
      title: 'Adicionar endereço',
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Label chips
            Row(
              children: ['Casa', 'Trabalho', 'Outro'].map((l) {
                final sel = l == _label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _label = l),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: sel ? Vv2.primary : Vv2Pastel.cream,
                        borderRadius: BorderRadius.circular(Vv2.rPill),
                        border: Border.all(
                          color: sel ? Vv2.primary : Vv2.pressedSurface,
                        ),
                      ),
                      child: Text(
                        l,
                        style: Vv2.t(
                          14,
                          20,
                          700,
                          color: sel ? Colors.white : Vv2.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _Field(
              ctrl: _cep,
              label: 'CEP',
              hint: '00000-000',
              keyboard: TextInputType.number,
              onChanged: _lookupCep,
              suffix: _loadingCep
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            _Field(ctrl: _street, label: 'Rua / Avenida', hint: 'Nome da rua'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _Field(
                    ctrl: _number,
                    label: 'Número',
                    hint: '123',
                    keyboard: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _Field(
                    ctrl: _complement,
                    label: 'Complemento',
                    hint: 'Apto, Bloco...',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Field(
              ctrl: _neighborhood,
              label: 'Bairro',
              hint: 'Nome do bairro',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _Field(
                    ctrl: _city,
                    label: 'Cidade',
                    hint: 'Rio de Janeiro',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: _Field(ctrl: _state, label: 'UF', hint: 'RJ'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            VvPillButton(
              label: 'Salvar endereço',
              onTap: () {
                if (_street.text.trim().isEmpty ||
                    _number.text.trim().isEmpty) {
                  vvSnack(
                    'Campo obrigatório',
                    'Preencha rua e número',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.error,
                    colorText: Colors.white,
                  );
                  return;
                }
                final saved = SavedAddress(
                  label: _label,
                  cep: _cep.text.trim(),
                  street: _street.text.trim(),
                  number: _number.text.trim(),
                  complement: _complement.text.trim(),
                  neighborhood: _neighborhood.text.trim(),
                  city: _city.text.trim(),
                  state: _state.text.trim(),
                );
                if (widget.existing != null) {
                  widget.controller.updateAddress(widget.existing!, saved);
                } else {
                  widget.controller.addAddress(saved);
                }
                widget.onSaved?.call(saved);
                Get.back();
                vvSnack(
                  'Endereço salvo',
                  widget.existing != null
                      ? '$_label atualizado com sucesso'
                      : '$_label adicionado com sucesso',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Add Card Sheet ───────────────────────────────────────────────────────────

class _AddCardSheet extends StatefulWidget {
  final ProfileController controller;
  const _AddCardSheet({required this.controller});
  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();

  @override
  void dispose() {
    for (final c in [_number, _holder, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VvSheet(
      title: 'Adicionar cartão',
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Field(
              ctrl: _number,
              label: 'Número do cartão',
              hint: '0000 0000 0000 0000',
              keyboard: TextInputType.number,
              inputFormatters: [_CardNumberFmt()],
            ),
            const SizedBox(height: 12),
            _Field(
              ctrl: _holder,
              label: 'Nome no cartão',
              hint: 'Como está no cartão',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final expiry = _Field(
                  ctrl: _expiry,
                  label: 'Validade',
                  hint: 'MM/AA',
                  keyboard: TextInputType.number,
                  inputFormatters: [_ExpiryFmt()],
                );
                final cvv = _Field(
                  ctrl: _cvv,
                  label: 'CVV',
                  hint: '•••',
                  keyboard: TextInputType.number,
                  obscure: true,
                );
                // Texto ampliado (130%): Validade e CVV um embaixo do outro.
                if (MediaQuery.textScalerOf(context).scale(10) > 12.5) {
                  return Column(
                    children: [expiry, const SizedBox(height: 12), cvv],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: expiry),
                    const SizedBox(width: 12),
                    Expanded(child: cvv),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            VvPillButton(
              label: 'Salvar cartão',
              onTap: () {
                final digits = _number.text.replaceAll(RegExp(r'\D'), '');
                if (digits.length < 16) {
                  vvSnack(
                    'Erro',
                    'Número do cartão inválido',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.error,
                    colorText: Colors.white,
                  );
                  return;
                }
                if (_holder.text.trim().isEmpty) {
                  vvSnack(
                    'Erro',
                    'Informe o nome no cartão',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.error,
                    colorText: Colors.white,
                  );
                  return;
                }
                final last4 = digits.substring(digits.length - 4);
                final brand = ProfileController.detectBrand(digits);
                widget.controller.addCard(
                  SavedCard(
                    holderName: _holder.text.trim().toUpperCase(),
                    lastFour: last4,
                    expiry: _expiry.text,
                    brand: brand,
                  ),
                );
                Get.back();
                vvSnack(
                  'Cartão salvo',
                  '$brand •••• $last4 adicionado',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.success,
                  colorText: Colors.white,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

// Simple input field helper
// ─── Addresses Sheet ─────────────────────────────────────────────────────────

class _AddressesSheet extends StatelessWidget {
  final ProfileController controller;
  const _AddressesSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return _BottomSheet(
      title: 'Endereços salvos',
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...controller.addresses.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VvInfoCard(
                  leading: _IconBubble(
                    a.label == 'Casa'
                        ? VvFn.addressHome
                        : a.label == 'Trabalho'
                        ? VvFn.addressWork
                        : VvFn.location,
                  ),
                  label: a.label,
                  value: a.fullLine,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CircleAction(
                        tooltip: 'Editar endereço ${a.label}',
                        label: 'Editar',
                        onTap: () {
                          Navigator.pop(context);
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => AddAddressSheet(
                              controller: controller,
                              existing: a,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      _CircleAction(
                        tooltip: 'Excluir endereço ${a.label}',
                        icon: VvFn.delete,
                        onTap: () => controller.removeAddress(a),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: VvPillButton(
                label: 'Adicionar endereço',
                onTap: () {
                  Navigator.pop(context);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => AddAddressSheet(controller: controller),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Payment Methods Sheet ────────────────────────────────────────────────────

class _PaymentMethodsSheet extends StatelessWidget {
  final ProfileController controller;
  const _PaymentMethodsSheet({required this.controller});

  Future<void> _confirmRemove(BuildContext context, SavedCard card) async {
    final ok = await vvConfirm(
      context,
      title: 'Excluir cartão?',
      message:
          '${card.brand} •••• ${card.lastFour} será removido dos seus métodos de pagamento.',
      confirmLabel: 'Excluir',
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    if (ok) controller.removeCard(card);
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheet(
      title: 'Métodos de pagamento',
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...controller.savedCards.map(
              (card) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VvInfoCard(
                  leading: const _IconBubble(VvFn.card),
                  label: '${card.brand} •••• ${card.lastFour}',
                  value: '${card.holderName} · Válido até ${card.expiry}',
                  trailing: _CircleAction(
                    tooltip:
                        'Excluir cartão ${card.brand} final ${card.lastFour}',
                    icon: VvFn.delete,
                    onTap: () => _confirmRemove(context, card),
                  ),
                ),
              ),
            ),
            if (controller.savedCards.length < ProfileController.maxCards)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: VvPillButton(
                  label: 'Adicionar cartão',
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _AddCardSheet(controller: controller),
                    );
                  },
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Limite de 5 cartões atingido. Exclua um para adicionar outro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Vv2.outline),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final TextInputType keyboard;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool obscure;
  final void Function(String)? onChanged;
  final Widget? suffix;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.hint,
    this.keyboard = TextInputType.text,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.obscure = false,
    this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w));
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      obscureText: obscure,
      onChanged: onChanged,
      style: Vv2.t(16, 22, 500, color: Vv2.text),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: Vv2.t(13, 16, 600, color: Vv2.textSecondary),
        floatingLabelStyle: Vv2.t(13, 16, 600, color: Vv2.textSecondary),
        hintStyle: Vv2.t(16, 22, 400, color: Vv2.outline),
        filled: true,
        fillColor: Vv2Pastel.cream,
        suffixIcon: suffix != null
            ? Padding(padding: const EdgeInsets.all(12), child: suffix)
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: b(Vv2.onPrimaryContainer.withValues(alpha: 0.55)),
        enabledBorder: b(Vv2.onPrimaryContainer.withValues(alpha: 0.55)),
        focusedBorder: b(Vv2.primary, 2),
      ),
    );
  }
}

class _PhoneMaskFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue val,
  ) {
    final digits = val.text.replaceAll(RegExp(r'\D'), '');
    final d = digits.length > 11 ? digits.substring(0, 11) : digits;
    final buf = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 0) buf.write('(');
      if (i == 2) buf.write(') ');
      if (i == 3 && d.length == 11) buf.write(' ');
      if (i == 6 && d.length <= 10) buf.write('-');
      if (i == 7 && d.length == 11) buf.write('-');
      buf.write(d[i]);
    }
    final text = buf.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _CardNumberFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue val,
  ) {
    final digits = val.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buf = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(limited[i]);
    }
    final text = buf.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue val,
  ) {
    final digits = val.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final text = limited.length > 2
        ? '${limited.substring(0, 2)}/${limited.substring(2)}'
        : limited;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

// ─── FAQ Item ─────────────────────────────────────────────────────────────────

class _FaqItem extends StatefulWidget {
  final String q, a;
  const _FaqItem({required this.q, required this.a});
  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Vv2Pastel.cream,
        borderRadius: BorderRadius.circular(Vv2.rControl),
        border: Border.all(
          color: _open
              ? Vv2.primary.withValues(alpha: 0.4)
              : Vv2.pressedSurface,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.q,
                      style: Vv2.t(
                        14,
                        20,
                        700,
                        color: _open ? Vv2.primary : Vv2.text,
                      ),
                    ),
                  ),
                  VvIcon(
                    _open ? VvFn.collapse : VvFn.expand,
                    color: _open ? Vv2.primary : Vv2.outline,
                  ),
                ],
              ),
            ),
          ),
          if (_open) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Text(
                widget.a,
                style: Vv2.t(14, 22, 400, color: Vv2.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Option Tile ──────────────────────────────────────────────────────────────

class _NotificationsSheet extends StatefulWidget {
  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  bool? _ofertas;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    MarketingOptIn.load().then((v) {
      if (mounted) setState(() => _ofertas = v);
    });
  }

  Future<void> _toggle(bool v) async {
    if (_saving) return;
    setState(() {
      _ofertas = v;
      _saving = true;
    });
    try {
      await MarketingOptIn.set(v);
      vvSnack(
        'Pronto!',
        v
            ? 'Você vai receber ofertas e novidades.'
            : 'Você não vai mais receber ofertas e novidades.',
        kind: VvSnackKind.success,
      );
    } catch (_) {
      if (mounted) setState(() => _ofertas = !v);
      vvSnack('Erro', 'Não foi possível salvar. Tente de novo.',
          kind: VvSnackKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_ofertas == null)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          _SwitchTile(
            'Ofertas e novidades',
            _ofertas!,
            _saving ? (_) {} : _toggle,
          ),
        const SizedBox(height: 12),
        Text(
          'Confirmações, avisos e lembretes das suas consultas são sempre enviados.',
          style: Vv2.t(14, 20, 500, color: Vv2.textSecondary),
        ),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: VvInfoCard(
      label: label,
      value: value ? 'Ativado' : 'Desativado',
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    ),
  );
}

/// Opção em pílula (espécie, sexo) com estado selecionado do 2.0.
class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final Widget? leading;
  final VoidCallback onTap;
  const _ChoicePill(
      {required this.label,
      required this.selected,
      this.leading,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? Vv2.pressedSurface : Vv2Pastel.cream,
          shape: StadiumBorder(
            side: BorderSide(
                color: selected
                    ? Vv2.onPrimaryContainer
                    : Vv2.pressedSurface),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Vv2.tapMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[leading!, const SizedBox(width: 6)],
                    Text(label,
                        style: Vv2.t(14, 20, selected ? 700 : 600,
                            color: Vv2.text)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _IconBubble extends StatelessWidget {
  final VvFn icon;
  const _IconBubble(this.icon);
  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: const BoxDecoration(
      color: Vv2.pressedSurface,
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: VvIcon(icon, color: Vv2.primary, size: 20),
  );
}

/// Ação circular branca dentro de um cartão (Editar / lixeira).
class _CircleAction extends StatelessWidget {
  final String tooltip;
  final String? label;
  final VvFn? icon;
  final VoidCallback onTap;
  const _CircleAction({
    required this.tooltip,
    this.label,
    this.icon,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: true,
    child: Material(
      color: Vv2.surface,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: Vv2.tapMin,
            minHeight: Vv2.tapMin,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label != null ? 10 : 0),
            child: Center(
              widthFactor: 1,
              child: icon != null
                  ? VvIcon(icon!, color: const Color(0xFF9B2C2C), size: 20)
                  : Text(
                      label ?? '',
                      style: Vv2.t(12.5, 16, 700, color: Vv2.primary),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HelpTile extends StatelessWidget {
  final VvFn icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _HelpTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => VvInfoCard(
    leading: VvIcon(icon, color: Vv2.primary, size: 22),
    label: title,
    value: subtitle,
    trailing: const VvIcon(VvFn.forward, color: Vv2.outline),
    onTap: onTap,
  );
}

// ─── Bottom Sheet wrapper ─────────────────────────────────────────────────────

class _BottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  const _BottomSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) =>
      VvSheet(title: title, children: [child]);
}
