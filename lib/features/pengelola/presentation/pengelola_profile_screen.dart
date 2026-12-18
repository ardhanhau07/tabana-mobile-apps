import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/models/tabana_models.dart';
import '../../../core/providers/tabana_providers.dart';
import '../../../core/theme/tabana_colors.dart';
import '../../../core/theme/tabana_spacing.dart';
import '../../../core/theme/tabana_typography.dart';
import '../../../core/widgets/tabana_badges.dart';
import '../../../core/widgets/tabana_button.dart';
import '../../../core/widgets/tabana_inputs.dart';
import '../../../core/widgets/tabana_profile_kit.dart';

/// Halaman Profil Pengelola Tempat Evakuasi.
/// Referensi Figma: node `448:3072` (dengan tempat) & `448:3118` (kosong).
class PengelolaProfileScreen extends ConsumerWidget {
  final VoidCallback onOpenShelters;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSync;

  const PengelolaProfileScreen({
    super.key,
    required this.onOpenShelters,
    required this.onOpenHistory,
    required this.onOpenSync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);
    final managedShelters = _managedShelters(appState);
    final totalOccupants = managedShelters.fold<int>(
      0,
      (sum, shelter) => sum + shelter.currentOccupancy,
    );
    final fullShelters = managedShelters
        .where((shelter) => shelter.currentOccupancy >= shelter.capacity)
        .length;

    return Column(
      children: [
        const TabanaProfilePageHeader(title: 'Profil'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              _buildIdentityCard(appState),
              const SizedBox(height: 14),
              _buildStatsRow(
                managedCount: managedShelters.length,
                totalOccupants: totalOccupants,
                fullCount: fullShelters,
              ),
              const SizedBox(height: 18),
              _buildShelterSectionHeader(),
              const SizedBox(height: 10),
              if (managedShelters.isEmpty)
                _buildEmptyShelterCard()
              else
                for (final shelter in managedShelters) ...[
                  _buildShelterCard(shelter),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 4),
              const TabanaProfileNote(
                icon: LucideIcons.lock,
                text:
                    'Anda hanya dapat melihat dan mengelola tempat evakuasi di area kelola Anda.',
              ),
              const SizedBox(height: 16),
              TabanaProfileMenuCard(
                items: [
                  TabanaProfileMenuItem(
                    icon: LucideIcons.pencil,
                    label: 'Ubah profil',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PengelolaEditProfileScreen(),
                      ),
                    ),
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.keyRound,
                    label: 'Ubah kata sandi',
                    onTap: () => showTabanaChangePasswordSheet(context),
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.fileText,
                    label: 'Tempat evakuasi saya',
                    onTap: onOpenShelters,
                  ),
                  TabanaProfileMenuItem(
                    icon: LucideIcons.history,
                    label: 'Riwayat perubahan',
                    onTap: onOpenHistory,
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

  List<EvacuationShelter> _managedShelters(TabanaAppState appState) {
    final area = appState.managedAreaLabel
        .replaceFirst('Kecamatan ', '')
        .toLowerCase();
    return appState.shelters.where((shelter) {
      return shelter.address.toLowerCase().contains(area) ||
          shelter.name.toLowerCase().contains(area);
    }).toList();
  }

  Widget _buildIdentityCard(TabanaAppState appState) {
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
            decoration: const BoxDecoration(
              color: TabanaColors.brandSoft,
              shape: BoxShape.circle,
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
                const TabanaProfileRoleBadge(
                  label: 'Pengelola Tempat Evakuasi',
                ),
                const SizedBox(height: 6),
                TabanaProfileMetaLine(
                  icon: LucideIcons.mapPin,
                  text: 'Area kelola: ${appState.managedAreaLabel}',
                ),
                const SizedBox(height: 3),
                TabanaProfileMetaLine(
                  icon: LucideIcons.phone,
                  text: appState.userPhone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow({
    required int managedCount,
    required int totalOccupants,
    required int fullCount,
  }) {
    final hasFullShelter = fullCount > 0;

    return Row(
      children: [
        Expanded(
          child: TabanaProfileStatCard(
            value: '$managedCount',
            label: 'Tempat dikelola',
            onTap: onOpenShelters,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TabanaProfileStatCard(
            value: '$totalOccupants',
            label: 'Total penghuni',
            onTap: onOpenShelters,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TabanaProfileStatCard(
            value: '$fullCount',
            label: 'Tempat penuh',
            backgroundColor: hasFullShelter
                ? TabanaColors.priorityCriticalSoft
                : TabanaColors.neutralSurface,
            borderColor: hasFullShelter
                ? TabanaColors.priorityCriticalBorder
                : TabanaColors.neutralBorder,
            valueColor: hasFullShelter
                ? TabanaColors.priorityCriticalText
                : null,
            onTap: onOpenShelters,
          ),
        ),
      ],
    );
  }

  Widget _buildShelterSectionHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Tempat saya',
            style: TabanaTypography.dashboardSubsection.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        GestureDetector(
          onTap: onOpenShelters,
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Text(
                'Lihat semua',
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: TabanaColors.brandDarkText,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                LucideIcons.chevronRight,
                size: 15,
                color: TabanaColors.brandDarkText,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShelterCard(EvacuationShelter shelter) {
    final status = _capacityStatus(shelter);
    final ratio = (shelter.currentOccupancy / shelter.capacity).clamp(0.0, 1.0);
    final isFull = status == ShelterCapacityStatus.penuh;

    return GestureDetector(
      onTap: onOpenShelters,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderCard,
          border: Border.all(color: TabanaColors.neutralBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    shelter.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TabanaTypography.dashboardBody.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TabanaShelterStatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: TabanaColors.neutralMuted,
                      color: isFull
                          ? TabanaColors.priorityCritical
                          : TabanaColors.brandPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${shelter.currentOccupancy} / ${shelter.capacity} penghuni',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 11,
                    color: isFull
                        ? TabanaColors.priorityCriticalText
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyShelterCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: TabanaColors.brandSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.home,
              size: 19,
              color: TabanaColors.brandDarkText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Belum ada tempat evakuasi di area Anda. Hubungi Pusat Komando Daerah.',
              style: TabanaTypography.dashboardBody.copyWith(
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ShelterCapacityStatus _capacityStatus(EvacuationShelter shelter) {
    if (shelter.capacity <= 0) return ShelterCapacityStatus.tersedia;
    if (shelter.currentOccupancy >= shelter.capacity) {
      return ShelterCapacityStatus.penuh;
    }
    if (shelter.currentOccupancy / shelter.capacity >= 0.8) {
      return ShelterCapacityStatus.hampirPenuh;
    }
    return ShelterCapacityStatus.tersedia;
  }
}

/// Form ubah profil pengelola tempat evakuasi.
/// Referensi Figma: node `448:3175`.
class PengelolaEditProfileScreen extends ConsumerStatefulWidget {
  const PengelolaEditProfileScreen({super.key});

  @override
  ConsumerState<PengelolaEditProfileScreen> createState() =>
      _PengelolaEditProfileScreenState();
}

class _PengelolaEditProfileScreenState
    extends ConsumerState<PengelolaEditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  String? _nameError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    final appState = ref.read(tabanaControllerProvider);
    _nameController = TextEditingController(text: appState.userFullName);
    _phoneController = TextEditingController(text: appState.userPhone);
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
                        const SizedBox(height: 14),
                        TabanaProfileReadOnlyField(
                          label: 'Area kelola',
                          value: appState.managedAreaLabel,
                        ),
                        const SizedBox(height: 14),
                        TabanaProfileReadOnlyField(
                          label: 'Wilayah',
                          value: appState.managedRegionLabel,
                        ),
                        const SizedBox(height: 8),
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
}
