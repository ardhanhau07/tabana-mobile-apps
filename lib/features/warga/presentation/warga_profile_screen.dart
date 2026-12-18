import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/providers/tabana_providers.dart';
import '../../../core/theme/tabana_colors.dart';
import '../../../core/theme/tabana_spacing.dart';
import '../../../core/theme/tabana_typography.dart';
import '../../../core/widgets/tabana_button.dart';
import '../../../core/widgets/tabana_inputs.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

/// Halaman Profil Warga / Pelapor (Figma node `18:7908`).
/// Menampilkan identitas, ringkasan laporan, dan pintasan pengaturan akun.
class WargaProfileScreen extends ConsumerWidget {
  final VoidCallback onOpenReports;
  final VoidCallback onOpenSync;

  const WargaProfileScreen({
    super.key,
    required this.onOpenReports,
    required this.onOpenSync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(tabanaControllerProvider);
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Column(
      children: [
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              Text('Profil', style: TabanaTypography.mobileTitle),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: TabanaColors.brandSoft,
                  borderRadius: TabanaRadius.borderPill,
                ),
                child: Text(
                  'Warga',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.brandDarkText,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              _buildIdentityCard(appState),
              const SizedBox(height: 14),
              _buildStatsRow(appState),
              const SizedBox(height: 16),
              _buildMenuCard(context, appState),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context, controller),
                  icon: const Icon(LucideIcons.logOut, size: 17),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TabanaColors.priorityCritical,
                    side: const BorderSide(
                      color: TabanaColors.priorityCriticalBorder,
                    ),
                    backgroundColor: TabanaColors.neutralSurface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: TabanaRadius.borderInput,
                    ),
                    textStyle: TabanaTypography.mobileControl.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Versi aplikasi 1.0.0',
                  style: TabanaTypography.mobileCaption.copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ],
    );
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
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: TabanaColors.neutralSurface,
              shape: BoxShape.circle,
              // border: Border.all(color: TabanaColors.brandPrimary, width: 2),
            ),
            child: Image.asset(
              'assets/images/Foto KTM Resize.jpg',
              fit: BoxFit.cover,
              alignment: Alignment
                  .topCenter, // Membantu wajah/kepala tidak terpotong di atas
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Text(
                    appState.userInitials,
                    style: TabanaTypography.mobileSubtitle.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: TabanaColors.brandDarkText,
                    ),
                  ),
                );
              },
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
                const SizedBox(height: 2),
                Text(
                  'Masyarakat',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: TabanaColors.brandDarkText,
                  ),
                ),
                const SizedBox(height: 6),
                _buildIdentityLine(LucideIcons.phone, appState.userPhone),
                const SizedBox(height: 3),
                _buildIdentityLine(
                  LucideIcons.mapPin,
                  appState.currentUserLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: TabanaColors.neutralTextSecondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(TabanaAppState appState) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            value: '${appState.userReportCount}',
            label: 'Laporan saya',
            onTap: onOpenReports,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            value: '${appState.validatedReportCount}',
            label: 'Tervalidasi',
            onTap: onOpenReports,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            value: '${appState.pendingSyncCount}',
            label: 'Menunggu sinkronisasi',
            backgroundColor: TabanaColors.priorityMediumSoft,
            borderColor: TabanaColors.priorityMediumBorder,
            trailingIcon: LucideIcons.arrowUpRight,
            onTap: onOpenSync,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required VoidCallback onTap,
    Color backgroundColor = TabanaColors.neutralSurface,
    Color borderColor = TabanaColors.neutralBorder,
    IconData? trailingIcon,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: TabanaRadius.borderInput,
          border: Border.all(color: borderColor),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TabanaTypography.mobileTitle.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 10,
                    height: 1.15,
                  ),
                ),
              ],
            ),
            if (trailingIcon != null)
              Positioned(
                right: 0,
                top: 0,
                child: Icon(
                  trailingIcon,
                  size: 14,
                  color: TabanaColors.neutralTextSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, TabanaAppState appState) {
    final items =
        <({IconData icon, String label, int? count, VoidCallback onTap})>[
          (
            icon: LucideIcons.pencil,
            label: 'Ubah profil',
            count: null,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WargaEditProfileScreen(),
              ),
            ),
          ),
          (
            icon: LucideIcons.keyRound,
            label: 'Ubah kata sandi',
            count: null,
            onTap: () => _showChangePasswordSheet(context),
          ),
          (
            icon: LucideIcons.fileText,
            label: 'Laporan saya',
            count: null,
            onTap: onOpenReports,
          ),
          (
            icon: LucideIcons.refreshCw,
            label: 'Status sinkronisasi',
            count: appState.pendingSyncCount,
            onTap: onOpenSync,
          ),
          (
            icon: LucideIcons.bell,
            label: 'Notifikasi',
            count: 3,
            onTap: () => _showNotificationsSheet(context),
          ),
          (
            icon: LucideIcons.helpCircle,
            label: 'Bantuan',
            count: null,
            onTap: () => _showHelpSheet(context),
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 54,
                endIndent: 16,
                color: TabanaColors.neutralBorder,
              ),
            InkWell(
              onTap: items[i].onTap,
              borderRadius: i == 0
                  ? const BorderRadius.vertical(top: Radius.circular(12))
                  : i == items.length - 1
                  ? const BorderRadius.vertical(bottom: Radius.circular(12))
                  : BorderRadius.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: TabanaColors.neutralMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        items[i].icon,
                        size: 15,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        items[i].label,
                        style: TabanaTypography.mobileControl.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (items[i].count != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: TabanaColors.brandSoft,
                          borderRadius: TabanaRadius.borderPill,
                        ),
                        child: Text(
                          '${items[i].count}',
                          style: TabanaTypography.mobileCaption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: TabanaColors.brandDarkText,
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: TabanaColors.neutralTextDisabled,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    TabanaController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk kembali untuk melaporkan kejadian.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: TabanaColors.priorityCritical,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      controller.logoutActiveRole(showOnboardingAgain: false);
    }
  }

  Future<void> _showNotificationsSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: TabanaColors.neutralSurface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notifikasi', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 12),
              _buildNotificationTile(
                icon: LucideIcons.alertTriangle,
                color: TabanaColors.priorityHigh,
                title: 'Peringatan dini Siaga 2',
                subtitle: 'Potensi banjir Citarum • 5 menit lalu',
              ),
              const SizedBox(height: 10),
              _buildNotificationTile(
                icon: LucideIcons.clipboardCheck,
                color: TabanaColors.priorityLow,
                title: 'Laporan LP-0248 diverifikasi',
                subtitle: 'Tim TRC menindaklanjuti laporan Anda • 1 jam lalu',
              ),
              const SizedBox(height: 10),
              _buildNotificationTile(
                icon: LucideIcons.tent,
                color: TabanaColors.infoPrimary,
                title: 'Posko Bale Warga tersedia',
                subtitle: 'Kapasitas 80/200 penghuni • 2 jam lalu',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TabanaColors.neutralBackground,
        borderRadius: TabanaRadius.borderInput,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TabanaTypography.dashboardBody.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showHelpSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: TabanaColors.neutralSurface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bantuan', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 8),
              Text(
                'Hubungi Posko Tanggap Bencana terdekat atau gunakan kanal berikut.',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              _buildHelpRow(
                LucideIcons.phone,
                'Call center BPBD',
                '0800-1-123-456',
              ),
              const SizedBox(height: 10),
              _buildHelpRow(
                LucideIcons.lifeBuoy,
                'Panduan penggunaan aplikasi',
                'Buka pusat bantuan Tabana',
              ),
              const SizedBox(height: 10),
              _buildHelpRow(
                LucideIcons.shieldCheck,
                'Kebijakan privasi',
                'Data hanya diakses pihak berwenang',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: TabanaColors.brandPrimary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showChangePasswordSheet(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorText;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: TabanaColors.neutralSurface,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ubah kata sandi', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 14),
              TabanaTextField(
                label: 'Kata sandi saat ini',
                controller: currentCtrl,
                hintText: 'Masukkan kata sandi lama',
                obscureText: true,
              ),
              const SizedBox(height: 12),
              TabanaTextField(
                label: 'Kata sandi baru',
                controller: newCtrl,
                hintText: 'Minimal 8 karakter',
                obscureText: true,
                errorText: errorText,
              ),
              const SizedBox(height: 12),
              TabanaTextField(
                label: 'Ulangi kata sandi baru',
                controller: confirmCtrl,
                hintText: 'Ketik ulang kata sandi baru',
                obscureText: true,
              ),
              const SizedBox(height: 18),
              TabanaButton(
                label: 'Simpan kata sandi',
                fullWidth: true,
                onPressed: () {
                  final newPass = newCtrl.text.trim();
                  final confirmPass = confirmCtrl.text.trim();
                  if (newPass.length < 8 || newPass != confirmPass) {
                    setSheetState(() {
                      errorText = newPass.length < 8
                          ? 'Kata sandi minimal 8 karakter.'
                          : 'Konfirmasi kata sandi belum sama.';
                    });
                    return;
                  }
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kata sandi berhasil diperbarui.'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Form ubah profil lengkap (Figma node `18:7971`).
class WargaEditProfileScreen extends ConsumerStatefulWidget {
  const WargaEditProfileScreen({super.key});

  @override
  ConsumerState<WargaEditProfileScreen> createState() =>
      _WargaEditProfileScreenState();
}

class _WargaEditProfileScreenState
    extends ConsumerState<WargaEditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final ImagePicker _picker = ImagePicker();

  String? _nameError;
  String? _phoneError;
  Uint8List? _pickedPhotoBytes;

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

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1080,
      );
      if (file == null || !mounted) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      if (bytes.length > 10 * 1024 * 1024) {
        ref
            .read(tabanaControllerProvider.notifier)
            .showToast('Ukuran foto melebihi 10 MB.', type: 'error');
        return;
      }

      setState(() {
        _pickedPhotoBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      ref
          .read(tabanaControllerProvider.notifier)
          .showToast('Gagal mengambil foto dari perangkat.', type: 'error');
    }
  }

  Future<void> _showPhotoSourceSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: TabanaColors.neutralSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pilih Sumber Foto',
                  style: TabanaTypography.mobileSubtitle,
                ),
                const SizedBox(height: 4),
                Text(
                  'Buka kamera perangkat untuk memotret langsung atau pilih foto dari penyimpanan internal.',
                  style: TabanaTypography.mobileCaption,
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: TabanaRadius.borderCard,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.camera);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      borderRadius: TabanaRadius.borderCard,
                      border: Border.all(color: TabanaColors.neutralBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: TabanaColors.brandSoft,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: const Icon(
                            LucideIcons.camera,
                            size: 20,
                            color: TabanaColors.brandPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Akses Kamera Perangkat',
                                style: TabanaTypography.dashboardBody.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ambil foto langsung dari kamera perangkat Anda',
                                style: TabanaTypography.mobileCaption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: TabanaRadius.borderCard,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickPhoto(ImageSource.gallery);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TabanaColors.neutralSurface,
                      borderRadius: TabanaRadius.borderCard,
                      border: Border.all(color: TabanaColors.neutralBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: TabanaColors.infoSoft,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: const Icon(
                            LucideIcons.folderOpen,
                            size: 20,
                            color: TabanaColors.infoPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ambil dari Penyimpanan Internal',
                                style: TabanaTypography.dashboardBody.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pilih berkas foto JPG/PNG dari memori internal atau galeri',
                                style: TabanaTypography.mobileCaption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(TabanaAppState appState) {
    final Widget imageWidget = _pickedPhotoBytes != null
        ? Image.memory(
            _pickedPhotoBytes!,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          )
        : Image.asset(
            'assets/images/Foto KTM Resize.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  appState.userInitials,
                  style: TabanaTypography.mobileTitle.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: TabanaColors.brandDarkText,
                  ),
                ),
              );
            },
          );

    return Container(
      width: 76,
      height: 76,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: TabanaColors.brandSoft,
        shape: BoxShape.circle,
        // border: Border.all(color: TabanaColors.brandPrimary, width: 2),
      ),
      child: imageWidget,
    );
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
                        Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _buildAvatar(appState),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: GestureDetector(
                                  onTap: () => _showPhotoSourceSheet(context),
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: TabanaColors.brandPrimary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: TabanaColors.neutralSurface,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.camera,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Wilayah',
                              style: TabanaTypography.dashboardControl.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: TabanaColors.neutralMuted,
                                borderRadius: TabanaRadius.borderInput,
                                border: Border.all(
                                  color: TabanaColors.neutralBorder,
                                ),
                              ),
                              child: Text(
                                appState.currentUserLocation,
                                style: TabanaTypography.mobileControl,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hanya baca',
                              style: TabanaTypography.mobileCaption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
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
