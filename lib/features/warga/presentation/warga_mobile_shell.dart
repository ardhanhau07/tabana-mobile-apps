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
import '../../../core/widgets/tabana_feedback.dart';
import '../../../core/widgets/tabana_navigation.dart';
import '../../../core/widgets/tabana_patterns.dart';
import '../../../core/widgets/tabana_report_card.dart';
import '../../../core/widgets/tabana_three_step_report_form.dart';
import '../../sync/presentation/mobile_sync_status_screen.dart';
import 'warga_profile_screen.dart';
import 'package:url_launcher/url_launcher.dart';

/// Alur Lengkap Mobile Warga (Pelapor):
/// - Beranda: status wilayah (aman / siaga / offline), aksi cepat, posko, & kejadian sekitar
/// - Formulir Lapor Kejadian 3 Langkah (`24:29178`): Kamera/Storage Picker + Parameter Dampak Dinamis
/// - Peta Kejadian & Tempat Evakuasi Interaktif dengan OpenStreetMap API (3 titik posko)
/// - Tempat Evakuasi, Profil Warga, Daftar Laporan & Detail Laporan
/// - Status Sinkronisasi (`24:30106`)
class WargaMobileShell extends ConsumerStatefulWidget {
  const WargaMobileShell({super.key});

  @override
  ConsumerState<WargaMobileShell> createState() => _WargaMobileShellState();
}

enum _WargaAuxScreen { none, reports, sync }

class _WargaMobileShellState extends ConsumerState<WargaMobileShell> {
  int _bottomNavIndex =
      0; // 0: Beranda, 1: Peta, 2: Lapor, 3: Evakuasi, 4: Profil
  _WargaAuxScreen _auxScreen = _WargaAuxScreen.none;
  DisasterReport? _inspectingReport;
  String? _initialReportCategory;

  void _openReportForm({String? category}) {
    setState(() {
      _inspectingReport = null;
      _auxScreen = _WargaAuxScreen.none;
      _initialReportCategory = category;
      _bottomNavIndex = 2;
    });
  }

  void _openReports() {
    setState(() {
      _inspectingReport = null;
      _auxScreen = _WargaAuxScreen.reports;
      _bottomNavIndex = 4;
    });
  }

  void _openSync() {
    setState(() {
      _inspectingReport = null;
      _auxScreen = _WargaAuxScreen.sync;
      _bottomNavIndex = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    Widget body;
    if (_inspectingReport != null) {
      body = _buildReportDetailScreen(_inspectingReport!, appState);
    } else if (_auxScreen == _WargaAuxScreen.reports) {
      body = _buildMyReportsScreen(appState, showBack: true);
    } else if (_auxScreen == _WargaAuxScreen.sync) {
      body = MobileSyncStatusScreen(
        onBack: () => setState(() => _auxScreen = _WargaAuxScreen.none),
      );
    } else {
      body = switch (_bottomNavIndex) {
        0 => _buildBerandaScreen(appState),
        1 => _buildMapAndShelterScreen(appState),
        2 => TabanaThreeStepReportForm(
          initialCategory: _initialReportCategory,
          onCancelOrBackToHome: () => setState(() {
            _initialReportCategory = null;
            _bottomNavIndex = 0;
          }),
          onReportSubmitted: (isOnline) {
            setState(() {
              _initialReportCategory = null;
              _auxScreen = _WargaAuxScreen.none;
              _bottomNavIndex = 0;
            });
          },
        ),
        3 => _buildEvacuationScreen(appState),
        _ => WargaProfileScreen(
          onOpenReports: _openReports,
          onOpenSync: _openSync,
        ),
      };
    }

    return Column(
      children: [
        Expanded(child: body),
        if (_inspectingReport == null)
          TabanaBottomNav(
            currentIndex: _bottomNavIndex,
            onTap: (index) {
              setState(() {
                _auxScreen = _WargaAuxScreen.none;
                _inspectingReport = null;
                if (index == 2) {
                  _initialReportCategory = null;
                }
                _bottomNavIndex = index;
              });
            },
            items: [
              const TabanaBottomNavItem(
                label: 'Beranda',
                icon: LucideIcons.home,
              ),
              const TabanaBottomNavItem(label: 'Peta', icon: LucideIcons.map),
              const TabanaBottomNavItem(
                label: 'Lapor',
                icon: LucideIcons.send,
                isCenterAction: true,
              ),
              const TabanaBottomNavItem(
                label: 'Evakuasi',
                icon: LucideIcons.tent,
              ),
              const TabanaBottomNavItem(
                label: 'Profil',
                icon: LucideIcons.user,
              ),
            ],
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. LAYAR BERANDA WARGA — Normal/Aman, Siaga 2, & Offline
  // ---------------------------------------------------------------------------
  Widget _buildBerandaScreen(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final isOffline = appState.isOfflineMode;
    final isSiaga = !isOffline && appState.earlyWarningActive;

    return Column(
      children: [
        _buildHomeHeader(appState, controller),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            children: [
              _buildStatusHero(
                appState,
                isOffline: isOffline,
                isSiaga: isSiaga,
              ),
              const SizedBox(height: 12),
              if (isSiaga) ...[
                _buildWarningBanner(controller),
                const SizedBox(height: 12),
              ],
              if (isOffline) ...[
                TabanaBanner(
                  type: TabanaBannerType.offline,
                  title: appState.connectionMode == ConnectionMode.offline
                      ? 'Mode Offline • ${appState.pendingSyncCount} antrean di SQLite'
                      : 'Estafet Bluetooth Aktif',
                  subtitle:
                      'Laporan disimpan di perangkat dan disinkronkan otomatis saat sinyal pulih.',
                  actionLabel: 'Lihat antrean →',
                  onActionTap: _openSync,
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                height: 52,
                width: double.infinity,
                child: Material(
                  color: TabanaColors.brandPrimary,
                  borderRadius: TabanaRadius.borderInput,
                  child: InkWell(
                    borderRadius: TabanaRadius.borderInput,
                    onTap: _openReportForm,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.send,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Lapor Kejadian',
                          style: TabanaTypography.mobileControl.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Lapor cepat', style: TabanaTypography.mobileSubtitle),
              const SizedBox(height: 10),
              _buildQuickReportGrid(),
              const SizedBox(height: 20),
              _buildSectionHeader(
                title: 'Tempat evakuasi terdekat',
                actionLabel: 'Lihat semua →',
                onActionTap: () => setState(() => _bottomNavIndex = 3),
              ),
              const SizedBox(height: 10),
              _buildNearestShelters(appState),
              const SizedBox(height: 20),
              _buildSectionHeader(
                title: 'Kejadian di sekitar Anda',
                actionLabel: 'Lihat peta →',
                onActionTap: () => setState(() => _bottomNavIndex = 1),
              ),
              const SizedBox(height: 10),
              for (final report in appState.reports.take(2)) ...[
                TabanaMobileReportCard(
                  report: report,
                  onDetailPressed: () =>
                      setState(() => _inspectingReport = report),
                ),
                const SizedBox(height: 10),
              ],
              if (appState.reports.length > 2)
                Center(
                  child: GestureDetector(
                    onTap: _openReports,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Lihat semua laporan (${appState.reports.length})',
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: TabanaColors.brandDarkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHomeHeader(
    TabanaAppState appState,
    TabanaController controller,
  ) {
    final int unreadCount = appState.pendingSyncCount > 0
        ? appState.pendingSyncCount
        : 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        color: TabanaColors.neutralSurface,
        border: Border(bottom: BorderSide(color: TabanaColors.neutralBorder)),
      ),
      child: Row(
        children: [
          // Logo tabana dari asset + teks "tabana" dan "masyarakat"
          Container(
            width: 40,
            height: 40,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: const Color(0xFFD97706),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Image.asset(
              'assets/images/logo_tabana.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  LucideIcons.users,
                  size: 21,
                  color: Color(0xFFFFFBEB),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'tabana',
                style: TabanaTypography.mobileTitle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: -0.5,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'masyarakat',
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  height: 1.15,
                  color: TabanaColors.neutralTextSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Chip status koneksi (Offline / Online / Bluetooth)
          TabanaConnectionChip(
            mode: appState.connectionMode,
            onTap: () {
              final next = switch (appState.connectionMode) {
                ConnectionMode.online => ConnectionMode.offline,
                ConnectionMode.offline => ConnectionMode.bluetooth,
                ConnectionMode.bluetooth => ConnectionMode.online,
              };
              controller.setConnectionMode(next);
            },
          ),
          const SizedBox(width: 10),
          // Tombol notifikasi lonceng dengan badge angka di pojok kanan atas
          Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: _showHomeNotifications,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: TabanaColors.neutralMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    LucideIcons.bell,
                    size: 20,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: TabanaColors.brandPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: 1,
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

  Widget _buildStatusHero(
    TabanaAppState appState, {
    required bool isOffline,
    required bool isSiaga,
  }) {
    final backgroundColor = isOffline
        ? TabanaColors.neutralMuted
        : isSiaga
        ? const Color(0xFFFFF1EC)
        : TabanaColors.priorityLowSoft;
    final borderColor = isOffline
        ? TabanaColors.neutralBorder
        : isSiaga
        ? TabanaColors.priorityHighBorder
        : TabanaColors.priorityLowBorder;
    final titleColor = isOffline
        ? TabanaColors.neutralText
        : isSiaga
        ? TabanaColors.priorityHighText
        : TabanaColors.priorityLowText;
    final statusText = isOffline
        ? 'offline'
        : isSiaga
        ? 'perlu waspada'
        : 'aman';
    final controller = ref.read(tabanaControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: TabanaRadius.borderCard,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isOffline
                      ? 'Terakhir diperbarui ${appState.formattedLastUpdated}'
                      : 'Diperbarui ${appState.formattedLastUpdated}',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 10.5,
                  ),
                ),
              ),
              _buildHeroStatusPill(isOffline: isOffline, isSiaga: isSiaga),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wilayah Anda',
                      style: TabanaTypography.mobileSubtitle.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      statusText,
                      style: TabanaTypography.mobileTitle.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.12,
                        letterSpacing: -0.5,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.mapPin,
                          size: 12,
                          color: TabanaColors.neutralTextSecondary,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            appState.currentUserLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: TabanaColors.neutralText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: appState.isLocating
                              ? null
                              : controller.refreshUserRealLocation,
                          child: Text(
                            appState.isLocating ? 'Memuat...' : 'Ubah',
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: TabanaColors.brandDarkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 66,
                height: 72,
                child: Opacity(
                  opacity: isOffline ? 0.55 : 1.0,
                  child: Image.asset(
                    'assets/icons/shield.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        LucideIcons.shield,
                        size: 56,
                        color: isOffline
                            ? TabanaColors.neutralTextDisabled
                            : TabanaColors.brandPrimary,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatusPill({
    required bool isOffline,
    required bool isSiaga,
  }) {
    final (background, foreground, border, icon, label) = isOffline
        ? (
            TabanaColors.neutralSurface,
            TabanaColors.brandDarkText,
            TabanaColors.priorityHighBorder,
            LucideIcons.wifiOff,
            'Offline',
          )
        : isSiaga
        ? (
            TabanaColors.priorityCritical,
            Colors.white,
            TabanaColors.priorityCritical,
            LucideIcons.alertTriangle,
            'Siaga 2',
          )
        : (
            TabanaColors.neutralSurface,
            TabanaColors.priorityLowText,
            TabanaColors.priorityLowBorder,
            LucideIcons.checkCircle2,
            'Aman',
          );

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: TabanaRadius.borderPill,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShieldIllustration({required bool isOffline}) {
    final shieldColor = isOffline
        ? TabanaColors.neutralTextDisabled
        : TabanaColors.brandPrimary;
    final borderColor = isOffline
        ? TabanaColors.neutralBorderStrong
        : TabanaColors.brandPrimary;

    return SizedBox(
      width: 66,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Icon(LucideIcons.shield, size: 66, color: shieldColor),
          const Icon(LucideIcons.home, size: 26, color: Colors.white),
          Positioned(
            right: 0,
            top: 4,
            child: Container(
              width: 17,
              height: 17,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: TabanaColors.neutralSurface,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 1.4),
              ),
              child: Icon(
                LucideIcons.plus,
                size: 10,
                color: isOffline
                    ? TabanaColors.neutralTextSecondary
                    : TabanaColors.brandPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(TabanaController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TabanaColors.priorityMediumSoft,
        borderRadius: TabanaRadius.borderInput,
        border: Border.all(color: TabanaColors.priorityMediumBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: TabanaColors.neutralSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.alertTriangle,
              size: 17,
              color: TabanaColors.priorityMediumText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Peringatan dini',
                  style: TabanaTypography.dashboardBody.copyWith(
                    fontWeight: FontWeight.w700,
                    color: TabanaColors.priorityMediumText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Potensi banjir Citarum. Hindari bantaran sungai.',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 12,
                    color: TabanaColors.priorityMediumText,
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => setState(() => _bottomNavIndex = 1),
                  child: Text(
                    'Lihat rute aman →',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TabanaColors.brandDarkText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: controller.dismissEarlyWarning,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.only(left: 6, bottom: 4),
              child: Icon(
                LucideIcons.x,
                size: 15,
                color: TabanaColors.priorityMediumText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onActionTap,
  }) {
    return Row(
      children: [
        Expanded(child: Text(title, style: TabanaTypography.mobileSubtitle)),
        GestureDetector(
          onTap: onActionTap,
          child: Text(
            actionLabel,
            style: TabanaTypography.mobileCaption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: TabanaColors.brandDarkText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickReportGrid() {
    final actions =
        <({String label, IconData icon, Color color, String category})>[
          (
            label: 'Banjir',
            icon: LucideIcons.waves,
            color: TabanaColors.infoPrimary,
            category: 'Banjir',
          ),
          (
            label: 'Gempa',
            icon: LucideIcons.activity,
            color: const Color(0xFF7C3AED),
            category: 'Gempa Bumi',
          ),
          (
            label: 'Longsor',
            icon: LucideIcons.mountain,
            color: const Color(0xFF92400E),
            category: 'Tanah Longsor',
          ),
          (
            label: 'Kebakaran',
            icon: LucideIcons.flame,
            color: TabanaColors.priorityCritical,
            category: 'Kebakaran',
          ),
          (
            label: 'Angin kencang',
            icon: LucideIcons.wind,
            color: TabanaColors.priorityLow,
            category: 'Angin Kencang',
          ),
          (
            label: 'Lainnya',
            icon: LucideIcons.moreHorizontal,
            color: TabanaColors.neutralTextSecondary,
            category: 'Lainnya',
          ),
        ];

    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final action in actions)
          Material(
            color: TabanaColors.neutralSurface,
            borderRadius: TabanaRadius.borderInput,
            child: InkWell(
              borderRadius: TabanaRadius.borderInput,
              onTap: () => _openReportForm(category: action.category),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: TabanaRadius.borderInput,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(action.icon, size: 20, color: action.color),
                    const SizedBox(height: 5),
                    Text(
                      action.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNearestShelters(TabanaAppState appState) {
    final shelters = appState.shelters.take(3).toList();
    if (shelters.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderInput,
          border: Border.all(color: TabanaColors.neutralBorder),
        ),
        child: Text(
          'Belum ada data tempat evakuasi.',
          style: TabanaTypography.mobileCaption,
        ),
      );
    }

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shelters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final shelter = shelters[index];
          return GestureDetector(
            onTap: () => setState(() => _bottomNavIndex = 3),
            child: Container(
              width: 214,
              padding: const EdgeInsets.all(12),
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
                      const Icon(
                        LucideIcons.home,
                        size: 15,
                        color: TabanaColors.brandPrimary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          shelter.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TabanaTypography.dashboardBody.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.mapPin,
                        size: 11,
                        color: TabanaColors.neutralTextSecondary,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          shelter.distanceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TabanaTypography.mobileCaption.copyWith(
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      TabanaShelterStatusBadge(status: shelter.status),
                    ],
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: shelter.currentOccupancy / shelter.capacity,
                      minHeight: 6,
                      backgroundColor: TabanaColors.neutralMuted,
                      color: shelter.status == ShelterCapacityStatus.penuh
                          ? TabanaColors.priorityCritical
                          : shelter.status == ShelterCapacityStatus.hampirPenuh
                          ? TabanaColors.priorityMedium
                          : TabanaColors.priorityLow,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${shelter.currentOccupancy} / ${shelter.capacity} penghuni',
                    style: TabanaTypography.mobileCaption.copyWith(
                      fontSize: 10.5,
                      color: TabanaColors.neutralText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showHomeMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: TabanaColors.neutralSurface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.user, size: 20),
              title: const Text('Profil saya'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                setState(() => _bottomNavIndex = 4);
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.fileText, size: 20),
              title: const Text('Laporan saya'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openReports();
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.refreshCw, size: 20),
              title: const Text('Status sinkronisasi'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openSync();
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.helpCircle, size: 20),
              title: const Text('Bantuan & panduan'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                ref
                    .read(tabanaControllerProvider.notifier)
                    .showToast(
                      'Panduan penggunaan Tabana dapat dilihat di menu Profil.',
                      type: 'info',
                    );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showHomeNotifications() {
    showModalBottomSheet<void>(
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
              _buildHomeNotificationRow(
                icon: LucideIcons.alertTriangle,
                color: TabanaColors.priorityHigh,
                title: 'Peringatan dini Siaga 2',
                subtitle: 'Potensi banjir Citarum • 5 menit lalu',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ref
                      .read(tabanaControllerProvider.notifier)
                      .restoreEarlyWarning();
                },
              ),
              const SizedBox(height: 10),
              _buildHomeNotificationRow(
                icon: LucideIcons.clipboardCheck,
                color: TabanaColors.priorityLow,
                title: 'Laporan LP-0248 diverifikasi',
                subtitle: 'Tim TRC menindaklanjuti laporan Anda • 1 jam lalu',
              ),
              const SizedBox(height: 10),
              _buildHomeNotificationRow(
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

  Widget _buildHomeNotificationRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final content = Container(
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
          if (onTap != null)
            const Icon(
              LucideIcons.chevronRight,
              size: 15,
              color: TabanaColors.neutralTextDisabled,
            ),
        ],
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }

  // ---------------------------------------------------------------------------
  // 2. LAYAR TEMPAT EVAKUASI (tab Evakuasi)
  // ---------------------------------------------------------------------------
  Widget _buildEvacuationScreen(TabanaAppState appState) {
    final shelters = appState.shelters;
    final totalCapacity = shelters.fold<int>(
      0,
      (sum, shelter) => sum + shelter.capacity,
    );
    final totalOccupancy = shelters.fold<int>(
      0,
      (sum, shelter) => sum + shelter.currentOccupancy,
    );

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
              const Icon(
                LucideIcons.tent,
                size: 20,
                color: TabanaColors.brandPrimary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tempat Evakuasi',
                  style: TabanaTypography.mobileSubtitle,
                ),
              ),
              TabanaConnectionChip(mode: appState.connectionMode),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TabanaColors.brandSoft,
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.priorityHighBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: TabanaColors.neutralSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.tent,
                        size: 20,
                        color: TabanaColors.brandDarkText,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${shelters.length} posko terdekat',
                            style: TabanaTypography.dashboardSubsection
                                .copyWith(color: TabanaColors.brandDarkText),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$totalOccupancy / $totalCapacity penghuni terdata',
                            style: TabanaTypography.mobileCaption.copyWith(
                              fontSize: 12,
                              color: TabanaColors.brandDarkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (final shelter in shelters) ...[
                _buildShelterDetailCard(shelter),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShelterDetailCard(EvacuationShelter shelter) {
    return Container(
      padding: const EdgeInsets.all(TabanaSpacing.s16),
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
              Text(
                '${shelter.code} • Jarak ${shelter.distanceLabel}',
                style: TabanaTypography.mobileCaption.copyWith(fontSize: 11.5),
              ),
              const Spacer(),
              TabanaShelterStatusBadge(status: shelter.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(shelter.name, style: TabanaTypography.mobileSubtitle),
          const SizedBox(height: 3),
          Text(
            shelter.address,
            style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: shelter.currentOccupancy / shelter.capacity,
              minHeight: 8,
              backgroundColor: TabanaColors.neutralMuted,
              color: shelter.status == ShelterCapacityStatus.penuh
                  ? TabanaColors.priorityCritical
                  : shelter.status == ShelterCapacityStatus.hampirPenuh
                  ? TabanaColors.priorityMedium
                  : TabanaColors.priorityLow,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Terisi ${shelter.currentOccupancy} / ${shelter.capacity} jiwa '
                  '(${shelter.vulnerableCount} kelompok rentan)',
                  style: TabanaTypography.mobileCaption.copyWith(
                    fontSize: 11.5,
                    color: TabanaColors.neutralText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TabanaButton(
                label: 'Lihat rute',
                variant: TabanaButtonVariant.sekunder,
                size: TabanaControlSize.dasbor,
                leadingIcon: LucideIcons.map,
                onPressed: () => _openExternalRoute(
                  context: context,
                  destLat: shelter.latitude,
                  destLng: shelter.longitude,
                  destinationName: shelter.name,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openExternalRoute({
    required BuildContext context,
    required double destLat,
    required double destLng,
    String? destinationName,
  }) async {
    const originLat = -6.991055695411229;
    const originLng = 107.62799318349924;

    final googleMapsUrl = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': '$originLat,$originLng',
      'destination': '$destLat,$destLng',
      'travelmode': 'driving',
    });

    try {
      final launched = await launchUrl(
        googleMapsUrl,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    } catch (_) {
      // Lanjut ke fallback geo:
    }

    final label = Uri.encodeComponent(destinationName ?? 'Posko Evakuasi');
    final geoUri = Uri.parse(
      'geo:$destLat,$destLng?q=$destLat,$destLng($label)',
    );

    try {
      final launchedGeo = await launchUrl(
        geoUri,
        mode: LaunchMode.externalApplication,
      );
      if (launchedGeo) return;
    } catch (_) {
      // Tampilkan snackbar jika memang gagal
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka aplikasi peta eksternal.'),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 2. LAYAR PETA KEJADIAN & TEMPAT EVAKUASI TERDEKAT (OpenStreetMap API - 3 Posko)
  // ---------------------------------------------------------------------------
  Widget _buildMapAndShelterScreen(TabanaAppState appState) {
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
              const Icon(
                LucideIcons.map,
                size: 20,
                color: TabanaColors.brandPrimary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Peta Situasi',
                  style: TabanaTypography.mobileSubtitle,
                ),
              ),
              TabanaConnectionChip(mode: appState.connectionMode),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return TabanaSituationMap(
                reports: appState.reports,
                shelters: appState.shelters,
                height: constraints.maxHeight,
                onReportSelected: (rep) {
                  setState(() => _inspectingReport = rep);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. LAYAR DAFTAR LAPORAN & RINGKASAN AI GEMINI
  // ---------------------------------------------------------------------------
  Widget _buildMyReportsScreen(
    TabanaAppState appState, {
    bool showBack = false,
  }) {
    return Column(
      children: [
        Container(
          height: 60,
          padding: EdgeInsets.symmetric(horizontal: showBack ? 12 : 20),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            children: [
              if (showBack) ...[
                GestureDetector(
                  onTap: () => setState(() {
                    _auxScreen = _WargaAuxScreen.none;
                    _bottomNavIndex = 4;
                  }),
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      LucideIcons.arrowLeft,
                      size: 20,
                      color: TabanaColors.neutralText,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  'Laporan Kejadian (${appState.reports.length})',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaButton(
                label: '+ Lapor',
                size: TabanaControlSize.dasbor,
                onPressed: _openReportForm,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: appState.reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final report = appState.reports[index];
              return TabanaMobileReportCard(
                report: report,
                onDetailPressed: () =>
                    setState(() => _inspectingReport = report),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. LAYAR DETAIL LAPORAN + HASIL TRIAGE AI GEMINI (RINGKASAN, DUPLIKAT, PRIORITAS)
  // ---------------------------------------------------------------------------
  Widget _buildReportDetailScreen(
    DisasterReport report,
    TabanaAppState appState,
  ) {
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
              GestureDetector(
                onTap: () => setState(() => _inspectingReport = null),
                child: const Icon(
                  LucideIcons.arrowLeft,
                  size: 20,
                  color: TabanaColors.neutralText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Detail ${report.code}',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaPriorityBadge(priority: report.priority),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (report.photoAssets.isNotEmpty)
                ClipRRect(
                  borderRadius: TabanaRadius.borderCard,
                  child: Image.asset(
                    report.photoAssets.first,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TabanaReportStatusBadge(status: report.status),
                  TabanaSyncBadge(state: report.syncState),
                ],
              ),
              const SizedBox(height: 12),
              Text(report.title, style: TabanaTypography.mobileTitle),
              const SizedBox(height: 6),
              Text(
                '${report.district} • ${report.addressDetail} • ${report.timeLabel}',
                style: TabanaTypography.mobileCaption,
              ),
              const SizedBox(height: 12),
              Text(
                report.description,
                style: TabanaTypography.mobileBody.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 16),

              // Panel AI Gemini (Ringkasan, Deteksi Duplikat, Prioritas)
              Container(
                padding: const EdgeInsets.all(TabanaSpacing.s16),
                decoration: BoxDecoration(
                  color: TabanaColors.brandSoft.withValues(alpha: 0.55),
                  borderRadius: TabanaRadius.borderCard,
                  border: Border.all(color: TabanaColors.brandPrimary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.sparkles,
                          size: 18,
                          color: TabanaColors.brandDarkText,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Analisis AI Gemini (Edge Function)',
                          style: TabanaTypography.dashboardSubsection.copyWith(
                            color: TabanaColors.brandDarkText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '1. Ringkasan Otomatis:',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.aiSummary ??
                          'Laporan ${report.category} berdampak pada ${report.affectedCount} warga dengan kondisi ${report.waterLevelCm}.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '2. Deteksi Duplikat (pgvector):',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.duplicateOfCode != null
                          ? 'Terindikasi Duplikat (${((report.similarityScore ?? 0.92) * 100).toStringAsFixed(0)}% kemiripan) dengan laporan induk ${report.duplicateOfCode}.'
                          : 'Laporan unik (tidak ditemukan duplikat pada radius 400m).',
                      style: TabanaTypography.mobileCaption.copyWith(
                        color: report.duplicateOfCode != null
                            ? TabanaColors.priorityMediumText
                            : TabanaColors.priorityLowText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '3. Rekomendasi Prioritas (${report.priority.label}):',
                      style: TabanaTypography.mobileCaption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: TabanaColors.neutralText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.aiRecommendedAction ??
                          'Kirim tim evakuasi perahu karet ke lokasi terdampak.',
                      style: TabanaTypography.mobileCaption.copyWith(
                        color: TabanaColors.neutralText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Linimasa Vertikal Riwayat Laporan
              TabanaVerticalTimeline(
                steps: [
                  (
                    title: 'Laporan dikirim warga',
                    timeAndActor:
                        '${report.timeLabel} • ${report.reporterName}',
                    detail:
                        'Tersimpan di SQLite lokal & disinkronkan ke Supabase.',
                    dotColor: TabanaColors.priorityLow,
                  ),
                  (
                    title:
                        'Dianalisis AI Gemini (Ringkasan, Duplikat, Prioritas)',
                    timeAndActor: 'Otomatis via Edge Function ai-triage',
                    detail:
                        'Prioritas direkomendasikan: ${report.priority.label}.',
                    dotColor: TabanaColors.brandPrimary,
                  ),
                  (
                    title: 'Tim Reaksi Cepat (TRC) ditugaskan',
                    timeAndActor: 'Menunggu konfirmasi lapangan',
                    detail: '2 perahu karet & 6 personel menuju lokasi.',
                    dotColor: TabanaColors.infoPrimary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
