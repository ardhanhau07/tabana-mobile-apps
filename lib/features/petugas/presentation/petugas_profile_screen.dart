import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/providers/tabana_providers.dart';
import '../../../core/theme/tabana_colors.dart';
import '../../../core/theme/tabana_spacing.dart';
import '../../../core/theme/tabana_typography.dart';
import '../../../core/widgets/tabana_button.dart';
import '../../../core/widgets/tabana_inputs.dart';
import '../../../core/widgets/tabana_profile_kit.dart';

/// Halaman Profil Petugas Lapangan / Relawan.
/// Referensi Figma: node `448:2461`, `448:2587`, `448:2713`, `448:2839`.
class PetugasProfileScreen extends ConsumerWidget {
  final VoidCallback onOpenTaskHistory;
  final VoidCallback onOpenSync;

  const PetugasProfileScreen({
    super.key,
    required this.onOpenTaskHistory,
    required this.onOpenSync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Column(
      children: [
        const TabanaProfilePageHeader(title: 'Profil'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              _buildIdentityCard(appState),
              const SizedBox(height: 14),
              _buildAvailabilityCard(context, appState, controller),
              const SizedBox(height: 14),
              _buildStatsRow(appState),
              const SizedBox(height: 16),
              TabanaProfileMenuCard(
                items: [
                  TabanaProfileMenuItem(
                    icon: LucideIcons.pencil,
                    label: 'Ubah profil',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PetugasEditProfileScreen(),
                      ),
                    ),
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.keyRound,
                    label: 'Ubah kata sandi',
                    onTap: () => showTabanaChangePasswordSheet(context),
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.clipboardList,
                    label: 'Riwayat tugas',
                    onTap: onOpenTaskHistory,
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.refreshCw,
                    label: 'Status sinkronisasi',
                    badgeCount: appState.pendingSyncCount,
                    onTap: onOpenSync,
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.bell,
                    label: 'Notifikasi',
                    badgeCount: 3,
                    onTap: () => showTabanaNotificationsSheet(context),
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.helpCircle,
                    label: 'Bantuan',
                    onTap: () => showTabanaHelpSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TabanaProfileFooter(controller: controller),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityCard(TabanaAppState appState) {
    final isRelawan = appState.officerIsRelawan;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.priorityHighBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TabanaColors.neutralSurface,
              shape: BoxShape.circle,
              border: Border.all(color: TabanaColors.brandPrimary, width: 2),
            ),
            child: Text(
              appState.userInitials,
              style: TabanaTypography.mobileSubtitle.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: TabanaColors.brandDarkText,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.userFullName,
                  style: TabanaTypography.mobileSubtitle.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TabanaProfileRoleBadge(label: appState.officerRoleLabel),
                    if (isRelawan) _buildVerifiedChip(),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: TabanaProfileMetaLine(
                        icon: LucideIcons.creditCard,
                        text: 'ID ${appState.officerLoginId}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: TabanaProfileMetaLine(
                        icon: LucideIcons.clock,
                        text: appState.officerShift,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isRelawan) ...[
                      Expanded(
                        child: TabanaProfileMetaLine(
                          icon: LucideIcons.users,
                          text: appState.officerTeamLabel,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: TabanaProfileMetaLine(
                        icon: LucideIcons.mapPin,
                        text: appState.managedRegionLabel,
                      ),
                    ),
                  ],
                ),
                if (isRelawan && appState.officerExpertise.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildExpertiseRow(appState.officerExpertise),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: TabanaColors.priorityLowSoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: TabanaColors.priorityLowBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.check,
            size: 11,
            color: TabanaColors.priorityLowText,
          ),
          const SizedBox(width: 3),
          Text(
            'Wajah terverifikasi',
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: TabanaColors.priorityLowText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertiseRow(List<String> skills) {
    return Wrap(
      spacing: 5,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Keahlian:',
          style: TabanaTypography.mobileCaption.copyWith(fontSize: 11),
        ),
        for (final skill in skills)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: TabanaColors.priorityHighBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.check,
                  size: 10,
                  color: TabanaColors.brandDarkText,
                ),
                const SizedBox(width: 3),
                Text(
                  skill,
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.brandDarkText,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAvailabilityCard(
    BuildContext context,
    TabanaAppState appState,
    TabanaController controller,
  ) {
    final available = appState.officerAvailable;
    final titleColor = available
        ? TabanaColors.priorityLowText
        : TabanaColors.priorityMediumText;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: available
            ? TabanaColors.priorityLowSoft
            : TabanaColors.priorityMediumSoft,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(
          color: available
              ? TabanaColors.priorityLowBorder
              : TabanaColors.priorityMediumBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tersedia untuk tugas',
                      style: TabanaTypography.dashboardBody.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      available
                          ? 'PKD hanya dapat menugaskan Anda bila status Tersedia.'
                          : 'Anda tidak menerima penugasan baru',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 11.5,
                        height: 1.35,
                        color: available
                            ? TabanaColors.priorityLowText
                            : TabanaColors.priorityMediumText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Switch(
                value: available,
                onChanged: (_) => controller.toggleOfficerAvailability(),
                activeThumbColor: Colors.white,
                activeTrackColor: TabanaColors.priorityLow,
                inactiveThumbColor: TabanaColors.neutralSurface,
                inactiveTrackColor: TabanaColors.neutralBorderStrong,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                LucideIcons.mapPin,
                size: 13,
                color: available
                    ? TabanaColors.priorityLowText
                    : TabanaColors.neutralTextSecondary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  available
                      ? 'Lokasi dibagikan ke PKD saat bertugas'
                      : 'Berbagi lokasi ke PKD',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 11.5,
                    color: available
                        ? TabanaColors.priorityLowText
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: available
                      ? TabanaColors.priorityLowBorder
                      : TabanaColors.neutralBorder,
                  borderRadius: TabanaRadius.borderPill,
                ),
                child: Text(
                  available ? 'Aktif' : 'Tidak dibagikan',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: available
                        ? TabanaColors.priorityLowText
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(TabanaAppState appState) {
    return Row(
      children: [
        Expanded(
          child: TabanaProfileStatCard(
            value: '${appState.officerActiveTaskCount}',
            label: 'Tugas aktif',
            valueColor: TabanaColors.brandDarkText,
            onTap: onOpenTaskHistory,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TabanaProfileStatCard(
            value: '${appState.officerCompletedTaskCount}',
            label: 'Selesai',
            valueColor: TabanaColors.priorityLow,
            onTap: onOpenTaskHistory,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TabanaProfileStatCard(
            value: '${appState.officerRejectedTaskCount}',
            label: 'Ditolak',
            valueColor: TabanaColors.priorityCritical,
            onTap: onOpenTaskHistory,
          ),
        ),
      ],
    );
  }
}

/// Form ubah profil petugas lapangan / relawan.
/// Referensi Figma: node `448:2839`.
class PetugasEditProfileScreen extends ConsumerStatefulWidget {
  const PetugasEditProfileScreen({super.key});

  @override
  ConsumerState<PetugasEditProfileScreen> createState() =>
      _PetugasEditProfileScreenState();
}

class _PetugasEditProfileScreenState
    extends ConsumerState<PetugasEditProfileScreen> {
  static const _shiftOptions = [
    'Shift pagi 07.00–15.00',
    'Shift siang 15.00–23.00',
    'Shift malam 23.00–07.00',
  ];
  static const _skillOptions = ['Medis', 'Evakuasi'];

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _shift;
  late Set<String> _skills;
  String? _nameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    final appState = ref.read(tabanaControllerProvider);
    _nameController = TextEditingController(text: appState.userFullName);
    _phoneController = TextEditingController(text: appState.userPhone);
    _shift = _shiftOptions.contains(appState.officerShift)
        ? appState.officerShift
        : _shiftOptions.first;
    _skills = Set<String>.from(appState.officerExpertise);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Nama tidak boleh kosong.' : null;
      _phoneError = phone.isEmpty ? 'Nomor HP tidak boleh kosong.' : null;
    });
    if (_nameError != null || _phoneError != null) return;

    final controller = ref.read(tabanaControllerProvider.notifier);
    controller.updateUserProfile(fullName: name, phone: phone);
    controller.updateOfficerDutyProfile(
      shift: _shift,
      expertise: _skills.toList(),
    );
    controller.showToast('Profil berhasil diperbarui.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFE5E7EB),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: TabanaColors.neutralBackground,
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: const BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      border: Border(
                        bottom: BorderSide(color: TabanaColors.neutralBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(
                            LucideIcons.arrowLeft,
                            size: 20,
                            color: TabanaColors.neutralText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Ubah Profil',
                          style: TabanaTypography.mobileSubtitle,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      children: [
                        TabanaTextField(
                          label: 'Nama',
                          controller: _nameController,
                          hintText: 'Nama lengkap',
                          errorText: _nameError,
                        ),
                        const SizedBox(height: 14),
                        TabanaTextField(
                          label: 'Nomor HP',
                          controller: _phoneController,
                          hintText: '0812-xxxx-7890',
                          errorText: _phoneError,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Keahlian',
                          style: TabanaTypography.dashboardControl.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final skill in _skillOptions)
                              _buildSkillChip(skill),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Waktu kerja',
                          style: TabanaTypography.dashboardControl.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildShiftDropdown(),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TabanaProfileReadOnlyField(
                                label: 'Tim',
                                value: appState.officerTeamLabel,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TabanaProfileReadOnlyField(
                                label: 'ID',
                                value: appState.officerLoginId,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Diatur oleh Pusat Komando Daerah',
                          style: TabanaTypography.mobileCaption.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 28),
                        TabanaButton(
                          label: 'Simpan perubahan',
                          fullWidth: true,
                          onPressed: _save,
                        ),
                      ],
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

  Widget _buildSkillChip(String skill) {
    final selected = _skills.contains(skill);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _skills.remove(skill);
          } else {
            _skills.add(skill);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFFFF7ED)
              : TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderPill,
          border: Border.all(
            color: selected
                ? TabanaColors.priorityHighBorder
                : TabanaColors.neutralBorderStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? LucideIcons.check : LucideIcons.plus,
              size: 13,
              color: selected
                  ? TabanaColors.brandDarkText
                  : TabanaColors.neutralTextSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              skill,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected
                    ? TabanaColors.brandDarkText
                    : TabanaColors.neutralTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderInput,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _shift,
          isExpanded: true,
          icon: const Icon(
            LucideIcons.chevronDown,
            size: 18,
            color: TabanaColors.neutralTextSecondary,
          ),
          style: TabanaTypography.mobileControl,
          items: [
            for (final option in _shiftOptions)
              DropdownMenuItem<String>(value: option, child: Text(option)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _shift = value);
          },
        ),
      ),
    );
  }
}
