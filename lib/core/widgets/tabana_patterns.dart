import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/tabana_models.dart';
import '../theme/tabana_colors.dart';
import '../theme/tabana_spacing.dart';
import '../theme/tabana_typography.dart';
import 'tabana_badges.dart';
import 'tabana_button.dart';

/// 1. Kartu Rekomendasi AI (Gemini API) dengan Bukti Transparan
/// Referensi Figma: Node `20:17109` (07 / Pustaka Komponen: Pola respons lapangan)
class TabanaAiRecommendationCard extends StatelessWidget {
  final AiPriorityRecommendation recommendation;
  final VoidCallback? onApprove;
  final VoidCallback? onModify;

  const TabanaAiRecommendationCard({
    super.key,
    required this.recommendation,
    this.onApprove,
    this.onModify,
  });

  @override
  Widget build(BuildContext context) {
    final isDecided = recommendation.decisionStatus != 'Menunggu Keputusan';

    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s20),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
        boxShadow: TabanaShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Lencana Rekomendasi AI + Prioritas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: const BoxDecoration(
                  color: TabanaColors.brandSoft,
                  borderRadius: TabanaRadius.borderPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      size: 14,
                      color: TabanaColors.brandDarkText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Rekomendasi AI Gemini',
                      style: TabanaTypography.escalationLabel.copyWith(
                        color: TabanaColors.brandDarkText,
                      ),
                    ),
                  ],
                ),
              ),
              TabanaPriorityBadge(priority: recommendation.recommendedPriority),
            ],
          ),
          const SizedBox(height: TabanaSpacing.s16),
          Text(
            recommendation.recommendedAction,
            style: TabanaTypography.mobileSubtitle,
          ),
          const SizedBox(height: 6),
          Text(
            'Disarankan berdasarkan ${recommendation.verifiedReportsCount} laporan warga terverifikasi & pemodelan tinggi genangan air.',
            style: TabanaTypography.dashboardBody.copyWith(
              color: TabanaColors.neutralTextSecondary,
            ),
          ),
          const SizedBox(height: TabanaSpacing.s16),
          // Bukti Pendukung
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: TabanaColors.neutralBackground,
              borderRadius: TabanaRadius.borderInput,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (
                  var i = 0;
                  i < recommendation.reasoningPoints.length;
                  i++
                ) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.fileCheck2,
                        size: 16,
                        color: TabanaColors.brandPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TabanaTypography.mobileCaption.copyWith(
                              color: TabanaColors.neutralText,
                              height: 1.4,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    '${recommendation.reasoningPoints[i].label}: ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: recommendation.reasoningPoints[i].detail,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TabanaSpacing.s16),
          if (isDecided)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: TabanaColors.priorityLowSoft,
                borderRadius: TabanaRadius.borderInput,
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.checkCircle2,
                    size: 16,
                    color: TabanaColors.priorityLow,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Status Keputusan: ${recommendation.decisionStatus} (${recommendation.currentPriority.label})',
                      style: TabanaTypography.mobileCaption.copyWith(
                        color: TabanaColors.priorityLowText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TabanaButton(
                    label: 'Setujui rekomendasi',
                    leadingIcon: LucideIcons.check,
                    size: TabanaControlSize.dasbor,
                    onPressed: onApprove,
                  ),
                ),
                const SizedBox(width: 10),
                TabanaButton(
                  label: 'Ubah manual',
                  variant: TabanaButtonVariant.sekunder,
                  size: TabanaControlSize.dasbor,
                  onPressed: onModify,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 2. Linimasa Vertikal Riwayat Kejadian (`LP-0248`)
/// Referensi Figma: Node `20:17109`
class TabanaVerticalTimeline extends StatelessWidget {
  final List<
    ({String title, String timeAndActor, String? detail, Color dotColor})
  >
  steps;

  const TabanaVerticalTimeline({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s20),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat laporan LP-0248',
            style: TabanaTypography.dashboardSubsection,
          ),
          const SizedBox(height: TabanaSpacing.s16),
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 20,
                    child: Column(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: steps[i].dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: TabanaColors.neutralBorder,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < steps.length - 1 ? 16 : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            steps[i].title,
                            style: TabanaTypography.dashboardBody.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            steps[i].timeAndActor,
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          if (steps[i].detail != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              steps[i].detail!,
                              style: TabanaTypography.mobileCaption.copyWith(
                                color: TabanaColors.neutralText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 3. Tahapan Formulir Laporan 3 Langkah (Stepper: 1. Kejadian, 2. Lokasi, 3. Tinjau)
/// Referensi Figma: Node `24:29192` & `20:17109`
class TabanaReportStepper extends StatelessWidget {
  final int currentStep; // 0, 1, 2
  final ValueChanged<int>? onStepTapped;

  const TabanaReportStepper({
    super.key,
    required this.currentStep,
    this.onStepTapped,
  });

  static const _labels = ['Kejadian', 'Lokasi', 'Tinjau'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onStepTapped != null ? () => onStepTapped!(i) : null,
              child: _buildStepItem(i),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStepItem(int index) {
    final isCompleted = index < currentStep;
    final isActive = index == currentStep;

    final Color circleBg;
    final BoxBorder? border;
    final Widget circleChild;

    if (isCompleted) {
      circleBg = TabanaColors.priorityLow;
      border = null;
      circleChild = const Icon(
        LucideIcons.check,
        size: 16,
        color: Colors.white,
      );
    } else if (isActive) {
      circleBg = TabanaColors.brandSoft;
      border = Border.all(color: TabanaColors.brandPrimary, width: 2);
      circleChild = Text(
        '${index + 1}',
        style: TabanaTypography.escalationLabel.copyWith(
          color: TabanaColors.brandDarkText,
        ),
      );
    } else {
      circleBg = TabanaColors.neutralMuted;
      border = null;
      circleChild = Text(
        '${index + 1}',
        style: TabanaTypography.escalationLabel.copyWith(
          color: TabanaColors.neutralTextSecondary,
        ),
      );
    }

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: circleBg,
            shape: BoxShape.circle,
            border: border,
          ),
          alignment: Alignment.center,
          child: circleChild,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            _labels[index],
            style: TabanaTypography.escalationLabel.copyWith(
              color: isActive || isCompleted
                  ? TabanaColors.neutralText
                  : TabanaColors.neutralTextSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// 4. Peta Situasi & Evakuasi Interaktif Berbasis OpenStreetMap API (`flutter_map`)
/// Menampilkan 3 Titik Posko Evakuasi di OpenMaps beserta Pin Kejadian / Lokasi Tugas.
class TabanaSituationMap extends StatelessWidget {
  final List<DisasterReport> reports;
  final List<EvacuationShelter> shelters;
  final ValueChanged<DisasterReport>? onReportSelected;
  final double height;
  final double centerLat;
  final double centerLng;
  final double initialZoom;
  final String? focusTaskLabel;
  final bool showIncidentPins;

  const TabanaSituationMap({
    super.key,
    required this.reports,
    required this.shelters,
    this.onReportSelected,
    this.height = 240,
    this.centerLat = -6.9865,
    this.centerLng = 107.6275,
    this.initialZoom = 17.0,
    this.focusTaskLabel,
    this.showIncidentPins = true,
  });

  static const _defaultThreeShelterPoints = <({String name, LatLng point})>[
    (name: 'Posko 1: SDN Dayeuhkolot 08', point: LatLng(-6.9852, 107.6285)),
    (name: 'Posko 2: Bale Warga Citeureup', point: LatLng(-6.9815, 107.6240)),
    (name: 'Posko 3: GOR Desa Baleendah', point: LatLng(-6.9945, 107.6310)),
  ];

  @override
  Widget build(BuildContext context) {
    final shelterPoints = shelters.length >= 3
        ? shelters
              .take(3)
              .map(
                (s) => (
                  name: s.name.trimLeft().toLowerCase().startsWith('posko')
                      ? s.name
                      : 'Posko: ${s.name}',
                  point: LatLng(s.latitude, s.longitude),
                ),
              )
              .toList()
        : _defaultThreeShelterPoints;

    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TabanaColors.mapCanvas,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(centerLat, centerLng),
              initialZoom: initialZoom,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'id.go.bnpb.tabana',
              ),
              MarkerLayer(
                markers: [
                  // 3 Poin Posko Evakuasi di OpenMaps
                  for (final posko in shelterPoints)
                    Marker(
                      point: posko.point,
                      width: 180,
                      height: 78,
                      alignment: Alignment.topCenter,
                      child: _MapPinMarker(
                        label: posko.name,
                        color: TabanaColors.priorityLow,
                        icon: LucideIcons.home,
                      ),
                    ),

                  // Pin Kejadian Aktif (jika diaktifkan)
                  if (showIncidentPins && reports.isNotEmpty)
                    Marker(
                      point: LatLng(
                        reports.first.latitude,
                        reports.first.longitude,
                      ),
                      width: 180,
                      height: 78,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: onReportSelected != null
                            ? () => onReportSelected!(reports.first)
                            : null,
                        child: _MapPinMarker(
                          label:
                              '${reports.first.code} • ${reports.first.priority.label}',
                          color: TabanaColors.priorityCritical,
                          icon: LucideIcons.alertTriangle,
                        ),
                      ),
                    ),
                  if (showIncidentPins && reports.length > 1)
                    Marker(
                      point: const LatLng(-6.9905, 107.6225),
                      width: 180,
                      height: 78,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: onReportSelected != null
                            ? () => onReportSelected!(reports[1])
                            : null,
                        child: _MapPinMarker(
                          label:
                              '${reports[1].code} • ${reports[1].priority.label}',
                          color: TabanaColors.brandPrimary,
                          icon: LucideIcons.waves,
                        ),
                      ),
                    ),

                  // Pin Fokus Penugasan (untuk Detail Tugas Petugas Lapangan)
                  if (focusTaskLabel != null)
                    Marker(
                      point: LatLng(centerLat, centerLng),
                      width: 190,
                      height: 78,
                      alignment: Alignment.topCenter,
                      child: _MapPinMarker(
                        label: focusTaskLabel!,
                        color: TabanaColors.infoPrimary,
                        icon: LucideIcons.navigation,
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Atribusi OpenStreetMap & Keterangan Posko di Bawah Peta
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: TabanaColors.neutralSurface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: TabanaColors.neutralBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.mapPin,
                    size: 12,
                    color: TabanaColors.priorityLow,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'OpenStreetMap • ${shelterPoints.length} Titik Posko Aktif',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: TabanaColors.neutralText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPinMarker extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _MapPinMarker({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Label dibatasi 2 baris & fleksibel agar tidak pernah meluap
        // melebihi tinggi kotak Marker di flutter_map.
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: TabanaColors.neutralSurface,
              borderRadius: BorderRadius.circular(6),
              boxShadow: TabanaShadows.mapPinShadow,
            ),
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.2),
              style: TabanaTypography.mobileCaption.copyWith(
                fontSize: 10,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: TabanaColors.neutralText,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: TabanaShadows.mapPinShadow,
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ],
    );
  }
}

/// 5. Keadaan Kosong (Empty State) & 6. Kerangka Pemuatan (Skeleton Loader)
/// Referensi Figma: Node `20:17109`
class TabanaEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const TabanaEmptyState({
    super.key,
    this.title = 'Wilayah terkendali',
    this.subtitle =
        'Tidak ada laporan darurat aktif di kecamatan ini pada 24 jam terakhir.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s24),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: TabanaColors.priorityLowSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              LucideIcons.shieldCheck,
              size: 24,
              color: TabanaColors.priorityLow,
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: TabanaTypography.dashboardSubsection),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TabanaTypography.mobileCaption,
          ),
        ],
      ),
    );
  }
}

class TabanaSkeletonCard extends StatelessWidget {
  const TabanaSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s20),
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
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: TabanaColors.neutralMuted,
                  borderRadius: TabanaRadius.borderInput,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      width: 120,
                      decoration: BoxDecoration(
                        color: TabanaColors.neutralSkeleton,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: 180,
                      decoration: BoxDecoration(
                        color: TabanaColors.neutralMuted,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              color: TabanaColors.neutralMuted,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: 220,
            decoration: BoxDecoration(
              color: TabanaColors.neutralMuted,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
