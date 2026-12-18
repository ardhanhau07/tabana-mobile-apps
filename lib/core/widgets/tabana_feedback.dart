import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_button.dart';

enum TabanaBannerType { offline, peringatanDini, errorSinkronisasi }

/// Spanduk Pemberitahuan Menetap (Offline, Peringatan Dini, & Error Sinkronisasi)
/// Referensi Figma: Node `20:17002` (06 / Pustaka Komponen: Umpan balik & keputusan)
class TabanaBanner extends StatelessWidget {
  final TabanaBannerType type;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const TabanaBanner({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, iconData) = switch (type) {
      TabanaBannerType.offline => (
        TabanaColors.brandSoft,
        TabanaColors.brandDarkText,
        LucideIcons.wifiOff,
      ),
      TabanaBannerType.peringatanDini => (
        TabanaColors.priorityMediumSoft,
        TabanaColors.priorityMediumText,
        LucideIcons.alertTriangle,
      ),
      TabanaBannerType.errorSinkronisasi => (
        TabanaColors.priorityCriticalSoft,
        TabanaColors.priorityCriticalText,
        LucideIcons.alertCircle,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: TabanaRadius.borderInput,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconData, size: 20, color: fgColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TabanaTypography.dashboardBody.copyWith(
                    color: fgColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TabanaTypography.mobileCaption.copyWith(
                    color: fgColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onActionTap,
              child: Text(
                actionLabel!,
                style: TabanaTypography.mobileCaption.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pemberitahuan Singkat (Toast: Berhasil, Error, Informasi)
/// Referensi Figma: Node `20:17002`
class TabanaToast extends StatelessWidget {
  final String title;
  final String message;
  final String type; // 'success' | 'error' | 'info'
  final VoidCallback? onClose;

  const TabanaToast({
    super.key,
    required this.title,
    required this.message,
    this.type = 'success',
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final (iconBg, iconColor, iconData) = switch (type) {
      'error' => (
        TabanaColors.priorityCriticalSoft,
        TabanaColors.priorityCritical,
        LucideIcons.xCircle,
      ),
      'info' => (
        TabanaColors.infoSoft,
        TabanaColors.infoPrimary,
        LucideIcons.info,
      ),
      _ => (
        TabanaColors.priorityLowSoft,
        TabanaColors.priorityLow,
        LucideIcons.checkCircle2,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s16),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
        boxShadow: TabanaShadows.floatingShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconData, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TabanaTypography.dashboardBody.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          if (onClose != null)
            GestureDetector(
              onTap: onClose,
              child: const Icon(
                LucideIcons.x,
                size: 16,
                color: TabanaColors.neutralTextSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Modal Konfirmasi & Destruktif Tabana
/// Referensi Figma: Node `20:17002`
class TabanaConfirmationModal extends StatelessWidget {
  final String title;
  final String description;
  final String summaryTitle;
  final String summarySubtitle;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const TabanaConfirmationModal({
    super.key,
    required this.title,
    required this.description,
    required this.summaryTitle,
    required this.summarySubtitle,
    required this.confirmLabel,
    this.cancelLabel = 'Batal',
    this.isDestructive = false,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final badgeBg = isDestructive
        ? TabanaColors.priorityCriticalSoft
        : TabanaColors.brandSoft;
    final badgeIconColor = isDestructive
        ? TabanaColors.priorityCritical
        : TabanaColors.brandPrimary;
    final summaryBg = isDestructive
        ? TabanaColors.priorityCriticalSoft
        : TabanaColors.neutralBackground;

    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s24),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
        boxShadow: TabanaShadows.floatingShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isDestructive ? LucideIcons.trash2 : LucideIcons.send,
                  size: 20,
                  color: badgeIconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: TabanaTypography.mobileSubtitle),
              ),
            ],
          ),
          const SizedBox(height: TabanaSpacing.s16),
          Text(
            description,
            style: TabanaTypography.dashboardBody.copyWith(
              color: TabanaColors.neutralTextSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: TabanaSpacing.s16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: summaryBg,
              borderRadius: TabanaRadius.borderInput,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summaryTitle,
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDestructive
                        ? TabanaColors.priorityCriticalText
                        : TabanaColors.neutralText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summarySubtitle,
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 12,
                    color: isDestructive
                        ? TabanaColors.priorityCritical
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TabanaSpacing.s16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TabanaButton(
                label: cancelLabel,
                variant: TabanaButtonVariant.sekunder,
                size: TabanaControlSize.dasbor,
                onPressed: onCancel,
              ),
              const SizedBox(width: 12),
              TabanaButton(
                label: confirmLabel,
                variant: isDestructive
                    ? TabanaButtonVariant.destruktif
                    : TabanaButtonVariant.primer,
                size: TabanaControlSize.dasbor,
                leadingIcon: isDestructive
                    ? LucideIcons.trash2
                    : LucideIcons.send,
                onPressed: onConfirm,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
