import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/tabana_providers.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_button.dart';
import 'tabana_inputs.dart';

/// Komponen bersama halaman Profil Petugas/Relawan & Pengelola Tempat Evakuasi.
/// Gaya mengikuti halaman Profil Warga (Figma node `448:2461`, `448:3072`).

/// Judul halaman profil dengan garis pemisah tipis.
class TabanaProfilePageHeader extends StatelessWidget {
  final String title;
  final String? trailingLabel;

  const TabanaProfilePageHeader({
    super.key,
    required this.title,
    this.trailingLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: TabanaColors.neutralSurface,
        border: Border(bottom: BorderSide(color: TabanaColors.neutralBorder)),
      ),
      child: Row(
        children: [
          Text(title, style: TabanaTypography.mobileTitle),
          const Spacer(),
          if (trailingLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: TabanaColors.brandSoft,
                borderRadius: TabanaRadius.borderPill,
              ),
              child: Text(
                trailingLabel!,
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: TabanaColors.brandDarkText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lencana peran berwarna oranye lembut di dalam kartu identitas.
class TabanaProfileRoleBadge extends StatelessWidget {
  final String label;

  const TabanaProfileRoleBadge({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: TabanaColors.brandSoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TabanaTypography.mobileCaption.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: TabanaColors.brandDarkText,
        ),
      ),
    );
  }
}

/// Baris ikon + teks kecil untuk metadata kartu identitas.
class TabanaProfileMetaLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const TabanaProfileMetaLine({
    super.key,
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: TabanaColors.neutralTextSecondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

/// Kartu statistik ringkas (angka besar di atas label).
class TabanaProfileStatCard extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color? valueColor;

  const TabanaProfileStatCard({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
    this.backgroundColor = TabanaColors.neutralSurface,
    this.borderColor = TabanaColors.neutralBorder,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TabanaTypography.mobileTitle.copyWith(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: valueColor,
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
      ),
    );
  }
}

/// Satu baris menu profil.
class TabanaProfileMenuItem {
  final IconData icon;
  final String label;
  final int? badgeCount;
  final VoidCallback onTap;

  const TabanaProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount,
  });
}

/// Kartu daftar menu profil dengan pemisah antar baris.
class TabanaProfileMenuCard extends StatelessWidget {
  final List<TabanaProfileMenuItem> items;

  const TabanaProfileMenuCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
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
                    if (items[i].badgeCount != null)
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
                          '${items[i].badgeCount}',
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
}

/// Kolom baca-saja untuk data yang diatur Pusat Komando Daerah.
class TabanaProfileReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final String? supportingText;

  const TabanaProfileReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.supportingText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TabanaTypography.dashboardControl.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: TabanaColors.neutralMuted,
            borderRadius: TabanaRadius.borderInput,
            border: Border.all(color: TabanaColors.neutralBorder),
          ),
          child: Text(
            value,
            style: TabanaTypography.mobileControl.copyWith(
              color: TabanaColors.neutralTextSecondary,
            ),
          ),
        ),
        if (supportingText != null) ...[
          const SizedBox(height: 4),
          Text(
            supportingText!,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 11),
          ),
        ],
      ],
    );
  }
}

/// Catatan kecil dengan ikon (mis. kunci area kelola).
class TabanaProfileNote extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? backgroundColor;

  const TabanaProfileNote({
    super.key,
    required this.icon,
    required this.text,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor ?? TabanaColors.neutralMuted,
        borderRadius: TabanaRadius.borderInput,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: TabanaColors.neutralTextSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol keluar + versi aplikasi di bagian bawah halaman profil.
class TabanaProfileFooter extends StatelessWidget {
  final TabanaController controller;

  const TabanaProfileFooter({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showTabanaLogoutDialog(context, controller),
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
    );
  }
}

Future<void> showTabanaLogoutDialog(
  BuildContext context,
  TabanaController controller,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Keluar dari akun?'),
      content: const Text('Anda perlu masuk kembali untuk melanjutkan.'),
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

Future<void> showTabanaNotificationsSheet(BuildContext context) {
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
            _notificationTile(
              icon: LucideIcons.alertTriangle,
              color: TabanaColors.priorityHigh,
              title: 'Peringatan dini Siaga 2',
              subtitle: 'Potensi banjir Citarum • 5 menit lalu',
            ),
            const SizedBox(height: 10),
            _notificationTile(
              icon: LucideIcons.clipboardCheck,
              color: TabanaColors.priorityLow,
              title: 'Laporan LP-0248 diverifikasi',
              subtitle: 'Tim TRC menindaklanjuti laporan Anda • 1 jam lalu',
            ),
            const SizedBox(height: 10),
            _notificationTile(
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

Widget _notificationTile({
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

Future<void> showTabanaHelpSheet(BuildContext context) {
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
            _helpRow(LucideIcons.phone, 'Call center BPBD', '0800-1-123-456'),
            const SizedBox(height: 10),
            _helpRow(
              LucideIcons.lifeBuoy,
              'Panduan penggunaan aplikasi',
              'Buka pusat bantuan Tabana',
            ),
            const SizedBox(height: 10),
            _helpRow(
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

Widget _helpRow(IconData icon, String title, String subtitle) {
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

Future<void> showTabanaChangePasswordSheet(BuildContext context) {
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
