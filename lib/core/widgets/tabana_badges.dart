import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/tabana_models.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';

/// Komponen Lencana Status Sistem Desain Tabana (6 Kelompok Status)
/// Referensi Figma: Node `20:16532` (03 / Pustaka Komponen: Status yang tidak ambigu)
class _PillBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color dotColor;

  const _PillBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: TabanaSpacing.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: TabanaRadius.borderPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TabanaTypography.badgeLabel.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}

/// 1. Lencana Tingkat Prioritas (Rendah, Sedang, Tinggi, Kritis)
class TabanaPriorityBadge extends StatelessWidget {
  final PriorityLevel priority;

  const TabanaPriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    switch (priority) {
      case PriorityLevel.rendah:
        return _PillBadge(
          label: priority.label,
          backgroundColor: TabanaColors.priorityLowSoft,
          textColor: TabanaColors.priorityLowText,
          dotColor: TabanaColors.priorityLow,
        );
      case PriorityLevel.sedang:
        return _PillBadge(
          label: priority.label,
          backgroundColor: TabanaColors.priorityMediumSoft,
          textColor: TabanaColors.priorityMediumText,
          dotColor: TabanaColors.priorityMedium,
        );
      case PriorityLevel.tinggi:
        return _PillBadge(
          label: priority.label,
          backgroundColor: TabanaColors.priorityHighSoft,
          textColor: TabanaColors.priorityHighText,
          dotColor: TabanaColors.priorityHigh,
        );
      case PriorityLevel.kritis:
        return _PillBadge(
          label: priority.label,
          backgroundColor: TabanaColors.priorityCriticalSoft,
          textColor: TabanaColors.priorityCriticalText,
          dotColor: TabanaColors.priorityCritical,
        );
    }
  }
}

/// 2. Lencana Tingkat Eskalasi Bencana (Siaga 4, Siaga 3, Siaga 2, Siaga 1)
class TabanaEscalationBadge extends StatelessWidget {
  final EscalationLevel level;

  const TabanaEscalationBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor) = switch (level) {
      EscalationLevel.siaga4 => (
        TabanaColors.priorityLow,
        TabanaColors.neutralTextDarkest,
      ),
      EscalationLevel.siaga3 => (
        TabanaColors.priorityMedium,
        TabanaColors.neutralTextDarkest,
      ),
      EscalationLevel.siaga2 => (
        TabanaColors.priorityHigh,
        TabanaColors.neutralTextDarkest,
      ),
      EscalationLevel.siaga1 => (TabanaColors.priorityCritical, Colors.white),
    };

    return Container(
      height: TabanaSpacing.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: TabanaRadius.borderPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fgColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            level.label,
            style: TabanaTypography.escalationLabel.copyWith(color: fgColor),
          ),
        ],
      ),
    );
  }
}

/// 3. Lencana Status Laporan (Menunggu, Diverifikasi, Terindikasi Duplikat, Ditindaklanjuti, Selesai)
class TabanaReportStatusBadge extends StatelessWidget {
  final ReportStatus status;

  const TabanaReportStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ReportStatus.menungguTinjauan:
        return const _PillBadge(
          label: 'Menunggu',
          backgroundColor: TabanaColors.neutralMuted,
          textColor: TabanaColors.neutralText,
          dotColor: TabanaColors.neutralTextSecondary,
        );
      case ReportStatus.diverifikasi:
        return const _PillBadge(
          label: 'Diverifikasi',
          backgroundColor: TabanaColors.infoSoft,
          textColor: TabanaColors.infoText,
          dotColor: TabanaColors.infoPrimary,
        );
      case ReportStatus.terindikasiDuplikat:
        return const _PillBadge(
          label: 'Terindikasi Duplikat',
          backgroundColor: TabanaColors.priorityMediumSoft,
          textColor: TabanaColors.priorityMediumText,
          dotColor: TabanaColors.priorityMedium,
        );
      case ReportStatus.ditindaklanjuti:
        return const _PillBadge(
          label: 'Ditindaklanjuti',
          backgroundColor: TabanaColors.brandSoft,
          textColor: TabanaColors.brandDarkText,
          dotColor: TabanaColors.brandPrimary,
        );
      case ReportStatus.ditolak:
        return const _PillBadge(
          label: 'Ditolak',
          backgroundColor: TabanaColors.priorityCriticalSoft,
          textColor: TabanaColors.priorityCriticalText,
          dotColor: TabanaColors.priorityCritical,
        );
      case ReportStatus.selesai:
        return const _PillBadge(
          label: 'Selesai',
          backgroundColor: TabanaColors.priorityLowSoft,
          textColor: TabanaColors.priorityLowText,
          dotColor: TabanaColors.priorityLow,
        );
    }
  }
}

/// 4. Lencana Status Sinkronisasi (Tersinkron vs Belum tersinkron)
class TabanaSyncBadge extends StatelessWidget {
  final SyncState state;

  const TabanaSyncBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case SyncState.tersinkron:
        return const _PillBadge(
          label: 'Tersinkron',
          backgroundColor: TabanaColors.priorityLowSoft,
          textColor: TabanaColors.priorityLowText,
          dotColor: TabanaColors.priorityLow,
        );
      case SyncState.belumTersinkron:
      case SyncState.sedangSinkron:
        return _PillBadge(
          label: state.label,
          backgroundColor: TabanaColors.brandSoft,
          textColor: TabanaColors.brandDarkText,
          dotColor: TabanaColors.brandPrimary,
        );
      case SyncState.gagal:
        return const _PillBadge(
          label: 'Gagal sinkron',
          backgroundColor: TabanaColors.priorityCriticalSoft,
          textColor: TabanaColors.priorityCriticalText,
          dotColor: TabanaColors.priorityCritical,
        );
    }
  }
}

/// Chip Status Koneksi di Header Mobile (`Online`, `Offline`, `Bluetooth`)
/// Sesuai dengan varian Figma Node `93:3126` & `93:3124`
class TabanaConnectionChip extends StatelessWidget {
  final ConnectionMode mode;
  final VoidCallback? onTap;

  const TabanaConnectionChip({super.key, required this.mode, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: switch (mode) {
        ConnectionMode.online => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: TabanaColors.priorityLowSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.wifi,
                size: 14,
                color: TabanaColors.priorityLow,
              ),
              const SizedBox(width: 5),
              Text(
                'Online',
                style: TabanaTypography.mobileCaption.copyWith(
                  color: TabanaColors.priorityLow,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ConnectionMode.offline => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: TabanaColors.brandSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.wifiOff,
                size: 14,
                color: TabanaColors.brandDarkText,
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Offline',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: TabanaColors.brandDarkText,
                    ),
                  ),
                  Text(
                    'Tersimpan di perangkat',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 9,
                      color: TabanaColors.brandDarkText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ConnectionMode.bluetooth => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: TabanaColors.infoSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.bluetooth,
                size: 14,
                color: TabanaColors.infoPrimary,
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Bluetooth',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: TabanaColors.infoText,
                    ),
                  ),
                  Text(
                    'Estafet ke perangkat',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 9,
                      color: TabanaColors.infoText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      },
    );
  }
}

/// 5. Lencana Status Tugas Lapangan (Menunggu, Berlangsung, Selesai)
class TabanaTaskStatusBadge extends StatelessWidget {
  final TaskStatus status;

  const TabanaTaskStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case TaskStatus.menunggu:
        return const _PillBadge(
          label: 'Tugas Baru',
          backgroundColor: TabanaColors.infoSoft,
          textColor: TabanaColors.neutralText,
          dotColor: TabanaColors.infoPrimary,
        );
      case TaskStatus.diterima:
      case TaskStatus.berlangsung:
        return const _PillBadge(
          label: 'Berlangsung',
          backgroundColor: TabanaColors.infoSoft,
          textColor: TabanaColors.infoText,
          dotColor: TabanaColors.infoPrimary,
        );
      case TaskStatus.ditolak:
        return const _PillBadge(
          label: 'Ditolak',
          backgroundColor: TabanaColors.priorityCriticalSoft,
          textColor: TabanaColors.priorityCriticalText,
          dotColor: TabanaColors.priorityCritical,
        );
      case TaskStatus.selesai:
        return const _PillBadge(
          label: 'Selesai',
          backgroundColor: TabanaColors.priorityLowSoft,
          textColor: TabanaColors.priorityLowText,
          dotColor: TabanaColors.priorityLow,
        );
    }
  }
}

/// 6. Lencana Status Kapasitas Tempat Evakuasi (Tersedia, Hampir penuh, Penuh)
class TabanaShelterStatusBadge extends StatelessWidget {
  final ShelterCapacityStatus status;

  const TabanaShelterStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ShelterCapacityStatus.tersedia:
        return const _PillBadge(
          label: 'Tersedia',
          backgroundColor: TabanaColors.priorityLowSoft,
          textColor: TabanaColors.priorityLowText,
          dotColor: TabanaColors.priorityLow,
        );
      case ShelterCapacityStatus.hampirPenuh:
        return const _PillBadge(
          label: 'Hampir penuh',
          backgroundColor: TabanaColors.priorityMediumSoft,
          textColor: TabanaColors.priorityMediumText,
          dotColor: TabanaColors.priorityMedium,
        );
      case ShelterCapacityStatus.penuh:
        return const _PillBadge(
          label: 'Penuh',
          backgroundColor: TabanaColors.priorityCriticalSoft,
          textColor: TabanaColors.priorityCriticalText,
          dotColor: TabanaColors.priorityCritical,
        );
    }
  }
}
