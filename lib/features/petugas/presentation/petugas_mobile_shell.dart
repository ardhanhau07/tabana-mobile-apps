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
import '../../../core/widgets/tabana_navigation.dart';
import '../../../core/widgets/tabana_patterns.dart';
import '../../../core/widgets/tabana_report_card.dart';
import '../../../core/widgets/tabana_three_step_report_form.dart';
import '../../sync/presentation/mobile_sync_status_screen.dart';
import 'petugas_profile_screen.dart';

/// Alur Lengkap Mobile Petugas Lapangan:
/// Referensi Figma: Node `174:3632`
/// - Tab Tugas Baru vs Sedang Dikerjakan menyaring daftar tugas sesuai pilihan
/// - Menu Lapor di Bottom Navbar menggunakan formulir 3 tahap yang sama dengan Masyarakat
/// - Detail Tugas menggunakan OpenStreetMap API (`flutter_map`)
class PetugasMobileShell extends ConsumerStatefulWidget {
  const PetugasMobileShell({super.key});

  @override
  ConsumerState<PetugasMobileShell> createState() => _PetugasMobileShellState();
}

class _PetugasMobileShellState extends ConsumerState<PetugasMobileShell> {
  int _bottomNavIndex = 0; // 0: Beranda, 1: Tugas, 2: Lapor, 3: Peta, 4: Profil
  int _taskTabFilter = 0; // 0: Tugas Baru, 1: Sedang Dikerjakan
  FieldTask? _selectedTask;
  bool _showingFieldResultForm = false;
  bool _showingSyncStatus = false;

  final _resultNotesController = TextEditingController(
    text:
        '18 warga lansia & balita telah dievakuasi menggunakan 2 perahu karet menuju SDN Dayeuhkolot 08. Arus masih cukup deras.',
  );
  final _evacuatedCountController = TextEditingController(text: '18');
  PhotoUploadState _docPhotoState = PhotoUploadState.terunggah;
  String _docPhotoName = 'evakuasi-trc-rw04.jpg';
  String _docPhotoMeta = '1,8 MB • Tersimpan di SQLite lokal';
  String _docPhotoAsset = 'assets/images/laporan_banjir_2.png';
  String? _docPhotoLocalFile;

  @override
  void dispose() {
    _resultNotesController.dispose();
    _evacuatedCountController.dispose();
    super.dispose();
  }

  /// Filter daftar tugas berdasarkan tab yang dipilih (`Tugas Baru` vs `Sedang Dikerjakan`)
  List<FieldTask> _filterTasks(List<FieldTask> allTasks) {
    if (_taskTabFilter == 0) {
      return allTasks.where((t) => t.status == TaskStatus.menunggu).toList();
    } else {
      return allTasks
          .where(
            (t) =>
                t.status == TaskStatus.diterima ||
                t.status == TaskStatus.berlangsung ||
                t.status == TaskStatus.selesai,
          )
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(tabanaControllerProvider);

    Widget body;
    if (_showingSyncStatus) {
      body = MobileSyncStatusScreen(
        onBack: () => setState(() => _showingSyncStatus = false),
      );
    } else if (_selectedTask != null && _showingFieldResultForm) {
      body = _buildFieldResultForm(_selectedTask!, appState);
    } else if (_selectedTask != null) {
      body = _buildTaskDetailScreen(_selectedTask!, appState);
    } else {
      body = switch (_bottomNavIndex) {
        0 => _buildOfficerBeranda(appState),
        1 => _buildTasksListScreen(appState),
        2 => TabanaThreeStepReportForm(
          onCancelOrBackToHome: () => setState(() => _bottomNavIndex = 0),
          onReportSubmitted: (_) {
            setState(() => _bottomNavIndex = 0);
          },
        ),
        3 => _buildOfficerMapScreen(appState),
        _ => PetugasProfileScreen(
          onOpenTaskHistory: () => setState(() {
            _bottomNavIndex = 1;
            _taskTabFilter = 1;
          }),
          onOpenSync: () => setState(() => _showingSyncStatus = true),
        ),
      };
    }

    return Column(
      children: [
        Expanded(child: body),
        if (_selectedTask == null && !_showingSyncStatus)
          TabanaBottomNav(
            currentIndex: _bottomNavIndex,
            onTap: (index) => setState(() => _bottomNavIndex = index),
            items: [
              const TabanaBottomNavItem(
                label: 'Beranda',
                icon: LucideIcons.home,
              ),
              const TabanaBottomNavItem(
                label: 'Tugas',
                icon: LucideIcons.clipboardList,
              ),
              const TabanaBottomNavItem(
                label: 'Lapor',
                icon: LucideIcons.send,
                isCenterAction: true,
              ),
              const TabanaBottomNavItem(label: 'Peta', icon: LucideIcons.map),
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
  // 1. BERANDA PETUGAS LAPANGAN (Node `174:3632`)
  // ---------------------------------------------------------------------------
  Widget _buildOfficerBeranda(TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final filteredTasks = _filterTasks(appState.tasks);
    final newTasksCount = appState.tasks
        .where((t) => t.status == TaskStatus.menunggu)
        .length;
    final activeTasksCount = appState.tasks
        .where(
          (t) =>
              t.status == TaskStatus.diterima ||
              t.status == TaskStatus.berlangsung,
        )
        .length;

    return Column(
      children: [
        // Kepala aplikasi (Node 174:3639) — Dirapikan dari ClipRRect sampai Column
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(
              bottom: BorderSide(color: TabanaColors.neutralBorder),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/logo_tabana.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'tabana',
                      style: TabanaTypography.mobileSubtitle.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'KOORDINASI BNPB • ${appState.formattedCurrentDate}',
                      style: TabanaTypography.overlineSection.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
              const Icon(
                LucideIcons.bellRing,
                size: 20,
                color: TabanaColors.brandPrimary,
              ),
            ],
          ),
        ),
        // Konten Utama (Node 174:3649)
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            children: [
              // Header Sapaan + Maskot Petugas (Node 174:3650)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Siap membantu, Andi.',
                          style: TabanaTypography.mobileTitle,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Petugas lapangan',
                              style: TabanaTypography.mobileCaption,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: TabanaColors.priorityLowText,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.mapPin,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    appState.currentUserLocation
                                        .split(',')
                                        .first,
                                    style: TabanaTypography.mobileCaption
                                        .copyWith(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/images/Icon Tabana 1.png',
                    width: 115,
                    // height: 76,
                    fit: BoxFit.contain,
                  ),
                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(12),
                  //   child: Image.asset(
                  //     'assets/images/Icon Tabana 1.png',
                  //     width: 115,
                  //     // height: 76,
                  //     fit: BoxFit.contain,
                  //   ),
                  // ),
                ],
              ),
              // Ketersediaan menerima tugas (Node 174:3651)
              Text(
                'Ketersediaan menerima tugas',
                style: TabanaTypography.mobileCaption.copyWith(
                  fontSize: 11,
                  color: TabanaColors.neutralText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: TabanaColors.neutralSurface,
                  borderRadius: TabanaRadius.borderInput,
                  border: Border.all(color: TabanaColors.neutralBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!appState.officerAvailable) {
                            controller.toggleOfficerAvailability();
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: appState.officerAvailable
                                ? TabanaColors.brandSoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (appState.officerAvailable) ...[
                                const Icon(
                                  LucideIcons.check,
                                  size: 15,
                                  color: TabanaColors.brandDarkText,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                'Tersedia',
                                style: TabanaTypography.escalationLabel
                                    .copyWith(
                                      color: appState.officerAvailable
                                          ? TabanaColors.brandDarkText
                                          : TabanaColors.neutralTextSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (appState.officerAvailable) {
                            controller.toggleOfficerAvailability();
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: !appState.officerAvailable
                                ? TabanaColors.priorityCriticalSoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Tidak tersedia',
                            style: TabanaTypography.escalationLabel.copyWith(
                              color: !appState.officerAvailable
                                  ? TabanaColors.priorityCriticalText
                                  : TabanaColors.neutralTextSecondary,
                              fontWeight: !appState.officerAvailable
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Ringkasan tugas metrik: Tugas aktif | Laporan saya (Node 174:3669)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: TabanaColors.neutralSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: TabanaColors.neutralBorder),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${appState.tasks.length}',
                            style: TabanaTypography.dashboardTitle.copyWith(
                              color: TabanaColors.brandDarkText,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Tugas aktif',
                              style: TabanaTypography.mobileCaption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: TabanaColors.neutralSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: TabanaColors.neutralBorder),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${appState.reports.length}',
                            style: TabanaTypography.dashboardTitle,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Laporan masuk',
                              style: TabanaTypography.mobileCaption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Daftar Tugas Header (Node 174:3676)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Tugas',
                      style: TabanaTypography.mobileSubtitle,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _bottomNavIndex = 1),
                    child: Row(
                      children: [
                        Text(
                          'Lihat Semua',
                          style: TabanaTypography.dashboardBody.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(LucideIcons.chevronRight, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Switcher Tugas Baru vs Sedang Dikerjakan (Node 174:3682)
              _buildTaskTabSwitcher(newTasksCount, activeTasksCount),
              const SizedBox(height: 12),

              // Kartu Tugas Lapangan yang Difilter Sesuai Tab (Node 174:3687)
              if (filteredTasks.isEmpty)
                TabanaEmptyState(
                  title: _taskTabFilter == 0
                      ? 'Tidak ada tugas baru'
                      : 'Belum ada tugas sedang dikerjakan',
                  subtitle: _taskTabFilter == 0
                      ? 'Seluruh tugas baru telah diterima dan masuk ke tab Sedang Dikerjakan.'
                      : 'Terima tugas dari tab Tugas Baru untuk memulai penanganan lapangan.',
                )
              else
                for (final task in filteredTasks) ...[
                  _buildTaskCard(task),
                  const SizedBox(height: 12),
                ],

              const SizedBox(height: 6),
              // Daftar Laporan Warga (Node 174:3688)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Laporan Warga',
                      style: TabanaTypography.mobileSubtitle,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _bottomNavIndex = 3),
                    child: Text(
                      'Lihat semua',
                      style: TabanaTypography.escalationLabel.copyWith(
                        color: TabanaColors.brandDarkText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (appState.reports.isNotEmpty)
                TabanaMobileReportCard(
                  report: appState.reports.first,
                  onDetailPressed: () {
                    setState(() {
                      _selectedTask = appState.tasks.first;
                    });
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskTabSwitcher(int newTasksCount, int activeTasksCount) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: TabanaColors.neutralSurface,
        borderRadius: TabanaRadius.borderInput,
        border: Border.all(color: TabanaColors.neutralBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _taskTabFilter = 0),
              child: Container(
                decoration: BoxDecoration(
                  color: _taskTabFilter == 0
                      ? TabanaColors.infoSoft
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Tugas Baru ($newTasksCount)',
                  style: TabanaTypography.escalationLabel.copyWith(
                    color: _taskTabFilter == 0
                        ? TabanaColors.infoText
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _taskTabFilter = 1),
              child: Container(
                decoration: BoxDecoration(
                  color: _taskTabFilter == 1
                      ? TabanaColors.brandHover
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Sedang Dikerjakan ($activeTasksCount)',
                  style: TabanaTypography.escalationLabel.copyWith(
                    color: _taskTabFilter == 1
                        ? Colors.white
                        : TabanaColors.neutralTextSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(FieldTask task) {
    return GestureDetector(
      onTap: () => setState(() => _selectedTask = task),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: TabanaColors.neutralSurface,
          borderRadius: TabanaRadius.borderCard,
          border: Border.all(color: TabanaColors.neutralBorder),
          boxShadow: TabanaShadows.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${task.code} • ${task.reportCode}',
                  style: TabanaTypography.mobileCaption.copyWith(fontSize: 12),
                ),
                TabanaPriorityBadge(priority: task.priority),
              ],
            ),
            const SizedBox(height: 6),
            Text(task.title, style: TabanaTypography.mobileSubtitle),
            const SizedBox(height: 8),
            Text(
              '${task.personnelCount} personel (${task.teamName}) • ${task.equipmentNotes}',
              style: TabanaTypography.dashboardBody.copyWith(
                color: TabanaColors.neutralTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  LucideIcons.mapPin,
                  size: 16,
                  color: TabanaColors.neutralTextSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${task.locationName} (${task.distanceLabel})',
                    style: TabanaTypography.mobileCaption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    TabanaTaskStatusBadge(status: task.status),
                    if (task.syncState != SyncState.tersinkron)
                      TabanaSyncBadge(state: task.syncState),
                  ],
                ),
                Text(
                  'Buka tugas →',
                  style: TabanaTypography.escalationLabel.copyWith(
                    color: TabanaColors.brandPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. DETAIL TUGAS & PETA OPENSTREETMAP API
  // ---------------------------------------------------------------------------
  Widget _buildTaskDetailScreen(FieldTask task, TabanaAppState appState) {
    final controller = ref.read(tabanaControllerProvider.notifier);
    final currentTask = appState.tasks.firstWhere(
      (t) => t.code == task.code,
      orElse: () => task,
    );

    final isCimenyan = currentTask.locationName.contains('Cimenyan');
    final taskLat = isCimenyan ? -6.8740 : -6.9889;
    final taskLng = isCimenyan ? 107.6620 : 107.6261;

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
                onTap: () => setState(() => _selectedTask = null),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Detail Tugas ${currentTask.code}',
                  style: TabanaTypography.mobileTitle,
                ),
              ),
              TabanaTaskStatusBadge(status: currentTask.status),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kejadian ${currentTask.incidentCode} • Laporan ${currentTask.reportCode}',
                          style: TabanaTypography.mobileCaption,
                        ),
                        TabanaPriorityBadge(priority: currentTask.priority),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentTask.title,
                      style: TabanaTypography.mobileSubtitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentTask.description,
                      style: TabanaTypography.dashboardBody,
                    ),
                    const Divider(height: 24),
                    _buildMetaItem(
                      LucideIcons.mapPin,
                      'Lokasi Penugasan',
                      '${currentTask.locationName} (${currentTask.distanceLabel})',
                    ),
                    const SizedBox(height: 10),
                    _buildMetaItem(
                      LucideIcons.users,
                      'Tim & Personel',
                      '${currentTask.teamName} • ${currentTask.personnelCount} personel',
                    ),
                    const SizedBox(height: 10),
                    _buildMetaItem(
                      LucideIcons.packageCheck,
                      'Peralatan Wajib',
                      currentTask.equipmentNotes,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Peta Rute & Lokasi Penugasan (OpenMaps)',
                style: TabanaTypography.dashboardSubsection,
              ),
              const SizedBox(height: 8),
              TabanaSituationMap(
                reports: appState.reports,
                shelters: appState.shelters,
                height: 220,
                centerLat: taskLat,
                centerLng: taskLng,
                initialZoom: 14.5,
                focusTaskLabel:
                    'Target ${currentTask.code}: ${currentTask.locationName.split(',').first}',
              ),
              if (currentTask.fieldResultNotes != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(TabanaSpacing.s16),
                  decoration: BoxDecoration(
                    color: TabanaColors.priorityLowSoft,
                    borderRadius: TabanaRadius.borderCard,
                    border: Border.all(color: TabanaColors.priorityLowBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hasil Penugasan Lapangan (${currentTask.evacuatedCount} warga dievakuasi)',
                        style: TabanaTypography.escalationLabel.copyWith(
                          color: TabanaColors.priorityLowText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentTask.fieldResultNotes!,
                        style: TabanaTypography.mobileCaption.copyWith(
                          color: TabanaColors.neutralText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: currentTask.status == TaskStatus.menunggu
              ? Row(
                  children: [
                    Expanded(
                      child: TabanaButton(
                        label: 'Tolak Tugas',
                        variant: TabanaButtonVariant.sekunder,
                        onPressed: () async {
                          await controller.updateTaskStatus(
                            currentTask.code,
                            TaskStatus.ditolak,
                          );
                          if (mounted) {
                            setState(() => _selectedTask = null);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TabanaButton(
                        label: 'Terima Penugasan',
                        leadingIcon: LucideIcons.check,
                        onPressed: () async {
                          await controller.updateTaskStatus(
                            currentTask.code,
                            TaskStatus.berlangsung,
                          );
                          if (mounted) {
                            setState(() => _taskTabFilter = 1);
                          }
                        },
                      ),
                    ),
                  ],
                )
              : TabanaButton(
                  label: 'Laporkan Hasil Penugasan',
                  leadingIcon: LucideIcons.clipboardCheck,
                  fullWidth: true,
                  onPressed: () {
                    setState(() => _showingFieldResultForm = true);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMetaItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: TabanaColors.brandPrimary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TabanaTypography.mobileCaption),
              Text(
                value,
                style: TabanaTypography.dashboardBody.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. FORMULIR HASIL PENUGASAN LAPANGAN (OFFLINE-CAPABLE)
  // ---------------------------------------------------------------------------
  Widget _buildFieldResultForm(FieldTask task, TabanaAppState appState) {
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
              GestureDetector(
                onTap: () => setState(() => _showingFieldResultForm = false),
                child: const Icon(LucideIcons.arrowLeft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hasil Penugasan ${task.code}',
                  style: TabanaTypography.mobileTitle,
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
              TabanaTextField(
                label: 'Jumlah warga berhasil dievakuasi *',
                controller: _evacuatedCountController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TabanaTextField(
                label: 'Catatan tindakan & kondisi terbaru di lapangan *',
                controller: _resultNotesController,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              TabanaPhotoUpload(
                label: 'Foto dokumentasi penanganan',
                state: _docPhotoState,
                fileName: _docPhotoName,
                fileMeta: _docPhotoMeta,
                assetPath: _docPhotoAsset,
                localFilePath: _docPhotoLocalFile,
                onPhotoSelected: (res) {
                  setState(() {
                    _docPhotoState = PhotoUploadState.terunggah;
                    _docPhotoName = res.fileName;
                    _docPhotoMeta = res.fileMeta;
                    _docPhotoAsset = res.assetPath;
                    _docPhotoLocalFile = res.localFilePath;
                  });
                },
                onRemove: () {
                  setState(() {
                    _docPhotoState = PhotoUploadState.kosong;
                    _docPhotoLocalFile = null;
                  });
                },
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: TabanaColors.neutralSurface,
            border: Border(top: BorderSide(color: TabanaColors.neutralBorder)),
          ),
          child: TabanaButton(
            label: appState.connectionMode == ConnectionMode.online
                ? 'Kirim & Tandai Tugas Selesai'
                : 'Simpan Hasil ke Antrean Offline',
            leadingIcon: LucideIcons.send,
            fullWidth: true,
            onPressed: () async {
              final count = int.tryParse(_evacuatedCountController.text) ?? 18;
              await controller.updateTaskStatus(
                task.code,
                TaskStatus.selesai,
                fieldNotes: _resultNotesController.text.trim(),
                evacuatedCount: count,
              );
              if (mounted) {
                setState(() {
                  _showingFieldResultForm = false;
                  _selectedTask = null;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTasksListScreen(TabanaAppState appState) {
    final filteredTasks = _filterTasks(appState.tasks);
    final newTasksCount = appState.tasks
        .where((t) => t.status == TaskStatus.menunggu)
        .length;
    final activeTasksCount = appState.tasks
        .where(
          (t) =>
              t.status == TaskStatus.diterima ||
              t.status == TaskStatus.berlangsung,
        )
        .length;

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
              Expanded(
                child: Text(
                  'Daftar Penugasan (${appState.tasks.length})',
                  style: TabanaTypography.mobileTitle,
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
              _buildTaskTabSwitcher(newTasksCount, activeTasksCount),
              const SizedBox(height: 14),
              if (filteredTasks.isEmpty)
                TabanaEmptyState(
                  title: _taskTabFilter == 0
                      ? 'Tidak ada tugas baru'
                      : 'Belum ada tugas sedang dikerjakan',
                  subtitle: _taskTabFilter == 0
                      ? 'Seluruh tugas baru telah diterima.'
                      : 'Terima tugas dari tab Tugas Baru terlebih dahulu.',
                )
              else
                for (final task in filteredTasks) ...[
                  _buildTaskCard(task),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOfficerMapScreen(TabanaAppState appState) {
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
              Expanded(
                child: Text(
                  'Peta Operasi Petugas',
                  style: TabanaTypography.mobileTitle,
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
              TabanaSituationMap(
                reports: appState.reports,
                shelters: appState.shelters,
                height: 300,
              ),
              const SizedBox(height: 16),
              for (final task in appState.tasks) ...[
                _buildTaskCard(task),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
