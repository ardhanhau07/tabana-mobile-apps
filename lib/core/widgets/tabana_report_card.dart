import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/tabana_models.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_badges.dart';

/// Kartu Laporan Mobile Tabana (Varian: Banjir, Kebakaran, Tanah Longsor, Gempa Bumi, Highlighted / Unhighlighted)
/// Referensi Figma: Node `50:4148` & `20:16678`
class TabanaMobileReportCard extends StatelessWidget {
  final DisasterReport report;
  final VoidCallback? onDetailPressed;
  final bool showSyncBadge;

  const TabanaMobileReportCard({
    super.key,
    required this.report,
    this.onDetailPressed,
    this.showSyncBadge = true,
  });

  Widget _buildCategorySymbol() {
    final categoryLower = report.category.toLowerCase();
    if (categoryLower.contains('longsor')) {
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: TabanaColors.infoSoft,
          borderRadius: TabanaRadius.borderInput,
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          'assets/icons/landslide.svg',
          width: 26,
          height: 26,
        ),
      );
    }
    if (categoryLower.contains('kebakaran')) {
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: TabanaColors.priorityCriticalSoft,
          borderRadius: TabanaRadius.borderInput,
        ),
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.flame,
          size: 22,
          color: TabanaColors.priorityCritical,
        ),
      );
    }
    if (categoryLower.contains('gempa')) {
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: TabanaColors.priorityHighSoft,
          borderRadius: TabanaRadius.borderInput,
        ),
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.activity,
          size: 22,
          color: TabanaColors.brandPrimary,
        ),
      );
    }

    // Default: Banjir (Waves icon)
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: TabanaColors.infoSoft,
        borderRadius: TabanaRadius.borderInput,
      ),
      alignment: Alignment.center,
      child: const Icon(
        LucideIcons.waves,
        size: 22,
        color: TabanaColors.infoPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = report.isHighlighted
        ? TabanaColors.brandPrimary
        : TabanaColors.neutralBorder;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(
          color: borderColor,
          width: report.isHighlighted ? 2 : 1,
        ),
        boxShadow: TabanaShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Simbol + Kode/Judul + Lencana Prioritas
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategorySymbol(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${report.code} • ${report.timeLabel}',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.title,
                      style: TabanaTypography.mobileSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TabanaPriorityBadge(priority: report.priority),
            ],
          ),
          const SizedBox(height: 10),
          // Deskripsi
          Text(
            report.description,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 13,
              height: 1.45,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (showSyncBadge &&
              (report.syncState != SyncState.tersinkron ||
                  report.status == ReportStatus.terindikasiDuplikat)) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (report.syncState != SyncState.tersinkron)
                  TabanaSyncBadge(state: report.syncState),
                if (report.status == ReportStatus.terindikasiDuplikat)
                  const TabanaReportStatusBadge(
                    status: ReportStatus.terindikasiDuplikat,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          // Footer: Lokasi + Tombol Detail Laporan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.mapPin,
                      size: 16,
                      color: TabanaColors.neutralTextSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        report.district,
                        style: TabanaTypography.mobileCaption.copyWith(
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDetailPressed,
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: const BoxDecoration(
                    color: TabanaColors.brandPrimary,
                    borderRadius: TabanaRadius.borderInput,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Detail laporan',
                    style: TabanaTypography.dashboardControl.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
