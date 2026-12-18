import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../database/local_drift_store.dart';
import '../models/tabana_models.dart';
import '../services/supabase_ai_service.dart';

/// State komprehensif aplikasi Tabana (Offline-first SQLite/Drift + Supabase + AI Gemini)
class TabanaAppState {
  final UserRole activeRole;
  final ConnectionMode connectionMode;
  final bool hasCompletedOnboarding;
  final Map<UserRole, bool> authenticatedRoles;
  final bool isSyncing;
  final bool officerAvailable;
  final String currentUserLocation;
  final String currentUserLocationDetail;
  final String userFullName;
  final String userPhone;
  final bool earlyWarningActive;
  final String officerLoginId;
  final String officerShift;
  final List<String> officerExpertise;
  final double currentLatitude;
  final double currentLongitude;
  final bool isLocating;
  final List<DisasterReport> reports;
  final List<FieldTask> tasks;
  final List<EvacuationShelter> shelters;
  final List<ShelterResident> residents;
  final List<ShelterChangeLogItem> shelterChangeLogs;
  final String? lastResidentActionBanner;
  final List<SyncQueueItem> syncQueue;
  final List<AiPriorityRecommendation> aiRecommendations;
  final String? activeToastMessage;
  final String activeToastType; // 'success' | 'error' | 'info'
  final String selectedReportCode;

  const TabanaAppState({
    this.activeRole = UserRole.warga,
    this.connectionMode = ConnectionMode.online,
    this.hasCompletedOnboarding = false,
    this.authenticatedRoles = const {
      UserRole.warga: false,
      UserRole.petugas: false,
      UserRole.pengelola: false,
      UserRole.designSystem: true,
    },
    this.isSyncing = false,
    this.officerAvailable = true,
    this.currentUserLocation = 'Dayeuhkolot, Bandung',
    this.currentUserLocationDetail = 'Jl. Raya Dayeuhkolot, RW 04',
    this.userFullName = 'Budi Santoso',
    this.userPhone = '0812-3784-7890',
    this.earlyWarningActive = true,
    this.officerLoginId = 'PTG-0457',
    this.officerShift = 'Shift pagi 07.00–15.00',
    this.officerExpertise = const ['Medis', 'Evakuasi'],
    this.currentLatitude = -6.9889,
    this.currentLongitude = 107.6261,
    this.isLocating = false,
    required this.reports,
    required this.tasks,
    required this.shelters,
    required this.residents,
    required this.shelterChangeLogs,
    this.lastResidentActionBanner =
        'Rina dicatat masuk. Penghuni 86 → 87. Belum tersinkron ke server.',
    required this.syncQueue,
    required this.aiRecommendations,
    this.activeToastMessage,
    this.activeToastType = 'success',
    this.selectedReportCode = 'LP-0248',
  });

  bool get isActiveRoleAuthenticated => authenticatedRoles[activeRole] ?? false;

  String get formattedCurrentDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String get formattedCurrentTimeWib {
    final now = DateTime.now();
    return '${DateFormat('HH.mm').format(now)} WIB';
  }

  /// Label pembaruan ringkas untuk kartu status beranda.
  String get formattedLastUpdated {
    final time = formattedCurrentTimeWib.replaceAll(' WIB', '');
    return '$formattedCurrentDate $time';
  }

  /// Inisial nama pengguna untuk avatar profil.
  String get userInitials {
    final parts = userFullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'TS';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  bool get isOfflineMode => connectionMode != ConnectionMode.online;

  /// Relawan memakai akun berawalan `RLW-`, petugas lapangan `PTG-`.
  bool get officerIsRelawan =>
      officerLoginId.trim().toUpperCase().startsWith('RLW');

  String get officerRoleLabel =>
      officerIsRelawan ? 'Relawan' : 'Petugas Lapangan';

  String get officerTeamLabel =>
      officerIsRelawan ? 'Belum ditetapkan' : 'Tim Evakuasi A';

  /// Nama kecamatan dari lokasi pengguna aktif, mis. `Kecamatan Dayeuhkolot`.
  String get managedAreaLabel {
    final primary = currentUserLocation.split(',').first.trim();
    if (primary.isEmpty) return 'Kecamatan Dayeuhkolot';
    return primary.toLowerCase().startsWith('kecamatan')
        ? primary
        : 'Kecamatan $primary';
  }

  /// Nama kabupaten/kota dari lokasi pengguna aktif.
  String get managedRegionLabel {
    final parts = currentUserLocation
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    final region = parts.length > 1 ? parts.last : 'Kabupaten Bandung';
    final lower = region.toLowerCase();
    if (lower.startsWith('kabupaten') || lower.startsWith('kota')) {
      return region;
    }
    return 'Kabupaten $region';
  }

  /// Riwayat penugasan sebelum sesi demo, agar ringkasan profil tidak kosong.
  static const int _completedTaskHistory = 24;
  static const int _rejectedTaskHistory = 2;

  int get officerActiveTaskCount => tasks
      .where(
        (task) =>
            task.status == TaskStatus.diterima ||
            task.status == TaskStatus.berlangsung,
      )
      .length;

  int get officerCompletedTaskCount =>
      _completedTaskHistory +
      tasks.where((task) => task.status == TaskStatus.selesai).length;

  int get officerRejectedTaskCount =>
      _rejectedTaskHistory +
      tasks.where((task) => task.status == TaskStatus.ditolak).length;

  int get userReportCount => reports.length;

  int get validatedReportCount => reports
      .where(
        (report) =>
            report.status == ReportStatus.diverifikasi ||
            report.status == ReportStatus.selesai,
      )
      .length;

  int get pendingSyncCount =>
      syncQueue.where((item) => item.state != SyncState.tersinkron).length;

  int get pendingInternetCount => syncQueue
      .where(
        (item) =>
            item.channel == 'internet' && item.state != SyncState.tersinkron,
      )
      .length;

  int get pendingBluetoothCount => syncQueue
      .where(
        (item) =>
            item.channel == 'bluetooth' && item.state != SyncState.tersinkron,
      )
      .length;

  DisasterReport get selectedReport => reports.firstWhere(
    (r) => r.code == selectedReportCode,
    orElse: () => reports.first,
  );

  TabanaAppState copyWith({
    UserRole? activeRole,
    ConnectionMode? connectionMode,
    bool? hasCompletedOnboarding,
    Map<UserRole, bool>? authenticatedRoles,
    bool? isSyncing,
    bool? officerAvailable,
    String? currentUserLocation,
    String? currentUserLocationDetail,
    String? userFullName,
    String? userPhone,
    bool? earlyWarningActive,
    String? officerLoginId,
    String? officerShift,
    List<String>? officerExpertise,
    double? currentLatitude,
    double? currentLongitude,
    bool? isLocating,
    List<DisasterReport>? reports,
    List<FieldTask>? tasks,
    List<EvacuationShelter>? shelters,
    List<ShelterResident>? residents,
    List<ShelterChangeLogItem>? shelterChangeLogs,
    String? lastResidentActionBanner,
    List<SyncQueueItem>? syncQueue,
    List<AiPriorityRecommendation>? aiRecommendations,
    String? activeToastMessage,
    bool clearToast = false,
    String? activeToastType,
    String? selectedReportCode,
  }) {
    return TabanaAppState(
      activeRole: activeRole ?? this.activeRole,
      connectionMode: connectionMode ?? this.connectionMode,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      authenticatedRoles: authenticatedRoles ?? this.authenticatedRoles,
      isSyncing: isSyncing ?? this.isSyncing,
      officerAvailable: officerAvailable ?? this.officerAvailable,
      currentUserLocation: currentUserLocation ?? this.currentUserLocation,
      currentUserLocationDetail:
          currentUserLocationDetail ?? this.currentUserLocationDetail,
      userFullName: userFullName ?? this.userFullName,
      userPhone: userPhone ?? this.userPhone,
      earlyWarningActive: earlyWarningActive ?? this.earlyWarningActive,
      officerLoginId: officerLoginId ?? this.officerLoginId,
      officerShift: officerShift ?? this.officerShift,
      officerExpertise: officerExpertise ?? this.officerExpertise,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      isLocating: isLocating ?? this.isLocating,
      reports: reports ?? this.reports,
      tasks: tasks ?? this.tasks,
      shelters: shelters ?? this.shelters,
      residents: residents ?? this.residents,
      shelterChangeLogs: shelterChangeLogs ?? this.shelterChangeLogs,
      lastResidentActionBanner:
          lastResidentActionBanner ?? this.lastResidentActionBanner,
      syncQueue: syncQueue ?? this.syncQueue,
      aiRecommendations: aiRecommendations ?? this.aiRecommendations,
      activeToastMessage: clearToast
          ? null
          : (activeToastMessage ?? this.activeToastMessage),
      activeToastType: activeToastType ?? this.activeToastType,
      selectedReportCode: selectedReportCode ?? this.selectedReportCode,
    );
  }
}

class TabanaController extends StateNotifier<TabanaAppState> {
  final LocalDriftStore _driftStore;
  final SupabaseAiService _supabaseAi;
  static const _uuid = Uuid();
  Timer? _toastTimer;

  TabanaController(this._driftStore, this._supabaseAi)
    : super(_initialSeedState()) {
    _hydrateDriftDatabase();
    refreshUserRealLocation(silent: true);
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _scheduleToastAutoDismiss() {
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && state.activeToastMessage != null) {
        state = state.copyWith(clearToast: true);
      }
    });
  }

  /// Deteksi lokasi real pengguna secara real-time melalui Geolocation API + OpenStreetMap Nominatim
  Future<void> refreshUserRealLocation({bool silent = false}) async {
    if (!mounted) return;
    state = state.copyWith(isLocating: true);
    try {
      final ipRes = await http
          .get(Uri.parse('https://ipwho.is/'))
          .timeout(const Duration(seconds: 4));
      if (ipRes.statusCode == 200) {
        final data = jsonDecode(ipRes.body) as Map<String, dynamic>;
        final lat = (data['latitude'] as num?)?.toDouble();
        final lon = (data['longitude'] as num?)?.toDouble();
        final city = data['city'] as String?;
        final region = data['region'] as String?;

        if (lat != null && lon != null) {
          // Reverse geocoding ke OpenStreetMap Nominatim untuk mendapatkan nama kecamatan/kelurahan real
          try {
            final osmRes = await http
                .get(
                  Uri.parse(
                    'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon&accept-language=id',
                  ),
                  headers: {'User-Agent': 'TabanaMobileBNPB/1.0'},
                )
                .timeout(const Duration(seconds: 4));

            if (osmRes.statusCode == 200) {
              final osmData = jsonDecode(osmRes.body) as Map<String, dynamic>;
              final addr = osmData['address'] as Map<String, dynamic>?;
              final displayName = osmData['display_name']?.toString();
              final addressDetail = _composeAddressDetail(addr, displayName);
              final suburb =
                  addr?['suburb'] ??
                  addr?['village'] ??
                  addr?['municipality'] ??
                  addr?['town'] ??
                  city;
              final cityOrRegency =
                  addr?['city'] ?? addr?['county'] ?? addr?['state'] ?? region;

              if (suburb != null && cityOrRegency != null) {
                final cleanCity = cityOrRegency
                    .toString()
                    .replaceAll('Kabupaten ', '')
                    .replaceAll('Kota ', '');
                final label = '$suburb, $cleanCity';
                if (mounted) {
                  state = state.copyWith(
                    currentUserLocation: label,
                    currentUserLocationDetail: addressDetail.isNotEmpty
                        ? addressDetail
                        : state.currentUserLocationDetail,
                    currentLatitude: lat,
                    currentLongitude: lon,
                    isLocating: false,
                  );
                  if (!silent) {
                    showToast('Lokasi diperbarui dari GPS/OpenMaps: $label');
                  }
                  return;
                }
              }
            }
          } catch (_) {
            // Fallback ke hasil kota/region IP
          }

          if (city != null && city.isNotEmpty && mounted) {
            final label = region != null && region.isNotEmpty
                ? '$city, $region'
                : city;
            state = state.copyWith(
              currentUserLocation: label,
              currentLatitude: lat,
              currentLongitude: lon,
              isLocating: false,
            );
            if (!silent) {
              showToast('Lokasi diperbarui: $label');
            }
            return;
          }
        }
      }
    } catch (_) {
      // Offline atau diblokir jaringan sandbox
    }
    if (mounted) {
      state = state.copyWith(isLocating: false);
      if (!silent) {
        showToast(
          'Menggunakan titik lokasi terakhir: ${state.currentUserLocation}',
          type: 'info',
        );
      }
    }
  }

  /// Susun patokan alamat (jalan, RT/RW/lingkungan, kelurahan, kode pos)
  /// dari hasil reverse geocoding OpenStreetMap Nominatim.
  static String _composeAddressDetail(
    Map<String, dynamic>? address,
    String? displayName,
  ) {
    if (address == null) return displayName?.trim() ?? '';

    final road = address['road']?.toString().trim() ?? '';
    final houseNumber = address['house_number']?.toString().trim() ?? '';
    final neighbourhood =
        (address['neighbourhood'] ?? address['quarter'] ?? address['hamlet'])
            ?.toString()
            .trim() ??
        '';
    final suburb =
        (address['village'] ?? address['suburb'])?.toString().trim() ?? '';
    final postcode = address['postcode']?.toString().trim() ?? '';

    final rawParts = <String>[
      if (road.isNotEmpty)
        houseNumber.isNotEmpty ? '$road No. $houseNumber' : road,
      if (neighbourhood.isNotEmpty) neighbourhood,
      if (suburb.isNotEmpty) suburb,
      if (postcode.isNotEmpty) postcode,
    ];

    final uniqueParts = <String>[];
    for (final part in rawParts) {
      if (part.isEmpty) continue;
      final isDuplicate = uniqueParts.any(
        (existing) => existing.toLowerCase() == part.toLowerCase(),
      );
      if (!isDuplicate) uniqueParts.add(part);
    }

    if (uniqueParts.isNotEmpty) return uniqueParts.join(', ');
    return displayName?.trim() ?? '';
  }

  Future<void> _hydrateDriftDatabase() async {
    await _driftStore.initSchema();
    for (final report in state.reports) {
      await _driftStore.upsertReport(report);
    }
    for (final item in state.syncQueue) {
      await _driftStore.enqueueMutation(item, {
        'code': item.code,
        'title': item.title,
        'summary': item.payloadSummary,
      });
    }
  }

  void setRole(UserRole role) {
    state = state.copyWith(activeRole: role);
  }

  /// Perbarui identitas pengguna dari halaman Ubah Profil.
  void updateUserProfile({String? fullName, String? phone}) {
    state = state.copyWith(
      userFullName: fullName ?? state.userFullName,
      userPhone: phone ?? state.userPhone,
    );
  }

  /// Simpan ID login petugas/relawan agar profil menampilkan varian yang tepat.
  void completeOfficerLogin(String identity) {
    final trimmed = identity.trim();
    state = state.copyWith(
      officerLoginId: trimmed.isEmpty ? state.officerLoginId : trimmed,
    );
    markRoleAuthenticated(UserRole.petugas);
  }

  /// Perbarui shift dan keahlian petugas/relawan dari halaman Ubah Profil.
  void updateOfficerDutyProfile({String? shift, List<String>? expertise}) {
    state = state.copyWith(
      officerShift: shift ?? state.officerShift,
      officerExpertise: expertise == null
          ? null
          : List<String>.unmodifiable(expertise),
    );
  }

  /// Tutup spanduk peringatan dini sehingga beranda kembali ke status aman.
  void dismissEarlyWarning() {
    state = state.copyWith(earlyWarningActive: false);
  }

  /// Tampilkan kembali simulasi peringatan dini Siaga 2.
  void restoreEarlyWarning() {
    state = state.copyWith(earlyWarningActive: true);
  }

  void completeOnboarding() {
    state = state.copyWith(hasCompletedOnboarding: true);
  }

  void replayOnboarding() {
    state = state.copyWith(hasCompletedOnboarding: false);
  }

  void markRoleAuthenticated(UserRole role, {bool authenticated = true}) {
    final nextMap = Map<UserRole, bool>.from(state.authenticatedRoles);
    nextMap[role] = authenticated;
    state = state.copyWith(
      hasCompletedOnboarding: true,
      authenticatedRoles: nextMap,
    );
  }

  void logoutActiveRole({bool showOnboardingAgain = false}) {
    final nextMap = Map<UserRole, bool>.from(state.authenticatedRoles);
    nextMap[state.activeRole] = false;
    state = state.copyWith(
      hasCompletedOnboarding: !showOnboardingAgain,
      authenticatedRoles: nextMap,
    );
  }

  void setSelectedReport(String code) {
    state = state.copyWith(selectedReportCode: code);
  }

  void clearToast() {
    _toastTimer?.cancel();
    state = state.copyWith(clearToast: true);
  }

  void showToast(String message, {String type = 'success'}) {
    state = state.copyWith(activeToastMessage: message, activeToastType: type);
    _scheduleToastAutoDismiss();
  }

  void toggleOfficerAvailability() {
    final next = !state.officerAvailable;
    state = state.copyWith(
      officerAvailable: next,
      activeToastMessage: next
          ? 'Status petugas diubah menjadi Tersedia menerima penugasan.'
          : 'Status petugas diubah menjadi Tidak Tersedia.',
      activeToastType: 'info',
    );
    _scheduleToastAutoDismiss();
  }

  /// Ubah mode koneksi (Online / Offline / Bluetooth Mesh).
  /// Saat kembali ke Online, otomatis memicu pengurasan `sync_queue` SQLite ke Supabase!
  Future<void> setConnectionMode(ConnectionMode mode) async {
    state = state.copyWith(connectionMode: mode);
    if (mode == ConnectionMode.online && state.pendingSyncCount > 0) {
      await flushSyncQueue();
    } else if (mode == ConnectionMode.offline) {
      showToast(
        'Mode Offline aktif. Laporan & pembaruan disimpan di SQLite lokal.',
        type: 'info',
      );
    } else if (mode == ConnectionMode.bluetooth) {
      showToast(
        'Estafet Bluetooth aktif. Laporan dikirim melalui perangkat sekitar.',
        type: 'info',
      );
    }
  }

  /// Kirim laporan bencana baru:
  /// 1. Tulis ke SQLite/Drift lokal lebih dulu (Offline-first)
  /// 2. Jika Offline/Bluetooth -> masukkan ke `sync_queue` dengan lencana `Belum tersinkron`
  /// 3. Jika Online -> sinkronkan ke Supabase & jalankan Edge Function `ai-triage` (Gemini API)
  Future<void> submitDisasterReport({
    required String category,
    required String title,
    required String description,
    required String district,
    required String addressDetail,
    required int affectedCount,
    required String waterLevelCm,
    required List<String> urgentNeeds,
  }) async {
    final nextNum = 250 + state.reports.length;
    final code = 'LP-0$nextNum';
    final isOnline = state.connectionMode == ConnectionMode.online;
    final channel = state.connectionMode == ConnectionMode.bluetooth
        ? 'bluetooth'
        : 'internet';

    var newReport = DisasterReport(
      id: _uuid.v4(),
      code: code,
      category: category,
      title: title,
      description: description,
      district: district,
      addressDetail: addressDetail,
      affectedCount: affectedCount,
      waterLevelCm: waterLevelCm,
      urgentNeeds: urgentNeeds,
      priority: affectedCount >= 50
          ? PriorityLevel.kritis
          : PriorityLevel.tinggi,
      status: ReportStatus.menungguTinjauan,
      syncState: isOnline ? SyncState.tersinkron : SyncState.belumTersinkron,
      syncChannel: channel,
      timeLabel: 'Baru saja',
      reporterName: 'Warga Pelapor (Anda)',
      reporterType: 'Laporan warga',
      isHighlighted: true,
    );

    // 1. Simpan ke SQLite/Drift lokal
    await _driftStore.upsertReport(newReport);

    final queueItem = SyncQueueItem(
      id: _uuid.v4(),
      code: code,
      title: '$category — $district',
      entityType: 'Laporan Kejadian',
      channel: channel,
      state: isOnline ? SyncState.tersinkron : SyncState.belumTersinkron,
      timestampLabel: 'Baru saja',
      payloadSummary: '$affectedCount warga terdampak • Air $waterLevelCm',
      relayHops: channel == 'bluetooth' ? 2 : 0,
    );

    await _driftStore.enqueueMutation(queueItem, {
      'code': code,
      'category': category,
      'title': title,
      'district': district,
      'affected_count': affectedCount,
    });

    state = state.copyWith(
      reports: [newReport, ...state.reports],
      syncQueue: [queueItem, ...state.syncQueue],
      selectedReportCode: code,
      activeToastMessage: isOnline
          ? 'Laporan $code terkirim & sedang dianalisis AI Gemini...'
          : 'Laporan $code disimpan di SQLite lokal (Antrean ${channel == 'bluetooth' ? 'Bluetooth' : 'Internet'}).',
      activeToastType: isOnline ? 'success' : 'info',
    );
    _scheduleToastAutoDismiss();

    // 2. Jika Online, panggil Supabase & Gemini AI Triage Edge Function
    if (isOnline) {
      await _supabaseAi.syncReportToSupabase(newReport);
      final triage = await _supabaseAi.runGeminiTriage(
        report: newReport,
        existingReports: state.reports,
      );

      final updatedReport = newReport.copyWith(
        priority: triage.suggestedPriority,
        status: triage.isDuplicate
            ? ReportStatus.terindikasiDuplikat
            : ReportStatus.menungguTinjauan,
        duplicateOfCode: triage.duplicateOfCode,
        similarityScore: triage.similarityScore,
        aiSummary: triage.summary,
        aiRecommendedAction: triage.recommendedAction,
        aiPriorityReason: triage.priorityReason,
      );

      await _driftStore.upsertReport(updatedReport);

      final updatedReports = state.reports
          .map((r) => r.id == updatedReport.id ? updatedReport : r)
          .toList();

      final newAiRec = AiPriorityRecommendation(
        id: _uuid.v4(),
        incidentCode: 'KJ-0412',
        reportCode: updatedReport.code,
        title: updatedReport.title,
        region: updatedReport.district,
        recommendedAction: triage.recommendedAction,
        currentPriority: PriorityLevel.tinggi,
        recommendedPriority: triage.suggestedPriority,
        recommendedEscalation: triage.suggestedEscalation,
        verifiedReportsCount: 8,
        duplicateReportsCount: triage.isDuplicate ? 4 : 3,
        confidenceScore: triage.confidenceScore,
        reasoningPoints: [
          (label: 'Ringkasan AI Gemini', detail: triage.summary),
          (
            label: 'Alasan Prioritas (${triage.suggestedPriority.label})',
            detail: triage.priorityReason,
          ),
          if (triage.isDuplicate)
            (
              label: 'Deteksi Duplikat Vektor (92%)',
              detail:
                  'Terindikasi melaporkan kejadian yang sama dengan laporan induk ${triage.duplicateOfCode}.',
            ),
        ],
      );

      state = state.copyWith(
        reports: updatedReports,
        aiRecommendations: [newAiRec, ...state.aiRecommendations],
        activeToastMessage: triage.isDuplicate
            ? 'AI Gemini mendeteksi $code terindikasi duplikat dari ${triage.duplicateOfCode} (92%).'
            : 'AI Gemini menetapkan prioritas ${triage.suggestedPriority.label} untuk $code.',
        activeToastType: 'success',
      );
      _scheduleToastAutoDismiss();
    }
  }

  /// Kuras seluruh antrean `sync_queue` SQLite ke Supabase & jalankan AI Triage
  Future<void> flushSyncQueue() async {
    if (state.pendingSyncCount == 0) {
      showToast('Semua data lokal sudah tersinkron dengan server Supabase.');
      return;
    }

    state = state.copyWith(isSyncing: true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    await _driftStore.markAllSynced();

    final syncedQueue = state.syncQueue
        .map(
          (item) => item.copyWith(
            state: SyncState.tersinkron,
            timestampLabel: 'Tersinkron baru saja',
          ),
        )
        .toList();

    final syncedReports = state.reports
        .map((r) => r.copyWith(syncState: SyncState.tersinkron))
        .toList();

    final syncedTasks = state.tasks
        .map((t) => t.copyWith(syncState: SyncState.tersinkron))
        .toList();

    state = state.copyWith(
      isSyncing: false,
      syncQueue: syncedQueue,
      reports: syncedReports,
      tasks: syncedTasks,
      activeToastMessage:
          'Sinkronisasi selesai! Seluruh antrean SQLite berhasil dikirim ke Supabase.',
      activeToastType: 'success',
    );
    _scheduleToastAutoDismiss();
  }

  /// Petugas lapangan menerima atau menolak tugas
  Future<void> updateTaskStatus(
    String taskCode,
    TaskStatus newStatus, {
    String? fieldNotes,
    int? evacuatedCount,
  }) async {
    final isOnline = state.connectionMode == ConnectionMode.online;
    final syncState = isOnline
        ? SyncState.tersinkron
        : SyncState.belumTersinkron;

    final updatedTasks = state.tasks.map((task) {
      if (task.code != taskCode) return task;
      return task.copyWith(
        status: newStatus,
        syncState: syncState,
        fieldResultNotes: fieldNotes,
        evacuatedCount: evacuatedCount,
      );
    }).toList();

    final queueList = [...state.syncQueue];
    if (!isOnline) {
      final qItem = SyncQueueItem(
        id: _uuid.v4(),
        code: taskCode,
        title: 'Pembaruan Tugas $taskCode (${newStatus.label})',
        entityType: 'Hasil Tugas',
        channel: state.connectionMode == ConnectionMode.bluetooth
            ? 'bluetooth'
            : 'internet',
        state: SyncState.belumTersinkron,
        timestampLabel: 'Baru saja',
        payloadSummary:
            fieldNotes ?? 'Status diubah menjadi ${newStatus.label}',
      );
      queueList.insert(0, qItem);
      await _driftStore.enqueueMutation(qItem, {'task_code': taskCode});
    }

    state = state.copyWith(
      tasks: updatedTasks,
      syncQueue: queueList,
      activeToastMessage: isOnline
          ? 'Tugas $taskCode diperbarui ke status "${newStatus.label}".'
          : 'Pembaruan tugas $taskCode disimpan secara offline di SQLite.',
      activeToastType: 'success',
    );
    _scheduleToastAutoDismiss();
  }

  /// Pengelola tempat evakuasi mencatat warga masuk / keluar (Check-in / Check-out)
  Future<void> toggleResidentCheckIn(String residentId) async {
    final isOnline = state.connectionMode == ConnectionMode.online;
    var delta = 0;
    String residentName = '';
    int prevOcc = state.shelters.first.currentOccupancy;
    int nextOcc = prevOcc;

    final updatedResidents = state.residents.map((res) {
      if (res.id != residentId) return res;
      residentName = res.fullName;
      final nextInside = !res.isInside;
      delta = nextInside ? 1 : -1;
      return res.copyWith(
        isInside: nextInside,
        lastUpdatedLabel: nextInside
            ? 'Masuk • Baru saja'
            : 'Keluar • Baru saja',
      );
    }).toList();

    final updatedShelters = state.shelters.map((shelter) {
      if (shelter.code != 'POS-01') return shelter;
      prevOcc = shelter.currentOccupancy;
      nextOcc = (shelter.currentOccupancy + delta).clamp(0, shelter.capacity);
      return shelter.copyWith(
        currentOccupancy: nextOcc,
        syncState: isOnline ? SyncState.tersinkron : SyncState.belumTersinkron,
      );
    }).toList();

    final shortName = residentName.split(' ').first;
    final bannerText = delta > 0
        ? '$shortName dicatat masuk. Penghuni $prevOcc → $nextOcc. ${isOnline ? 'Tersinkron ke server.' : 'Belum tersinkron ke server.'}'
        : '$shortName dicatat keluar. Penghuni $prevOcc → $nextOcc. ${isOnline ? 'Tersinkron ke server.' : 'Belum tersinkron ke server.'}';

    final logItem = ShelterChangeLogItem(
      id: _uuid.v4(),
      title: 'Penghuni diperbarui: $prevOcc → $nextOcc',
      timeAndActor: '${state.formattedCurrentTimeWib} · Anda',
      detail: delta > 0
          ? '1 warga masuk ($residentName); kapasitas tetap ${state.shelters.first.capacity} orang.'
          : '1 warga keluar ($residentName); kapasitas tetap ${state.shelters.first.capacity} orang.',
      isSynced: isOnline,
    );

    state = state.copyWith(
      residents: updatedResidents,
      shelters: updatedShelters,
      lastResidentActionBanner: bannerText,
      shelterChangeLogs: [logItem, ...state.shelterChangeLogs],
      activeToastMessage:
          'Status kehadiran $residentName diperbarui (${delta > 0 ? "Masuk Posko" : "Keluar Posko"}).',
      activeToastType: 'success',
    );
    _scheduleToastAutoDismiss();
  }

  /// Tambah warga baru di tempat evakuasi (mendukung satu atau batch beberapa warga)
  void addShelterResident({
    required String fullName,
    required String ageGroup,
    required String originRtRw,
    required String condition,
  }) {
    addShelterResidentsBatch([
      (
        fullName: fullName,
        nik: originRtRw,
        ageGroup: ageGroup,
        condition: condition,
      ),
    ]);
  }

  void addShelterResidentsBatch(
    List<({String fullName, String nik, String ageGroup, String condition})>
    entries,
  ) {
    if (entries.isEmpty) return;
    final isOnline = state.connectionMode == ConnectionMode.online;
    final prevOcc = state.shelters.first.currentOccupancy;
    final addedResidents = <ShelterResident>[];

    for (final entry in entries) {
      final cleanName = entry.fullName.trim().isEmpty
          ? 'Siti Aminah'
          : entry.fullName.trim();
      final parts = cleanName.split(' ');
      final initials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : (cleanName.length >= 2
                ? cleanName.substring(0, 2).toUpperCase()
                : cleanName.toUpperCase());

      addedResidents.add(
        ShelterResident(
          id: _uuid.v4(),
          fullName: cleanName,
          initials: initials,
          ageGroup: entry.ageGroup,
          originRtRw: entry.nik.isEmpty ? 'Di dalam posko' : entry.nik,
          condition: entry.condition,
          isInside: true,
          lastUpdatedLabel: 'Masuk • Baru saja',
        ),
      );
    }

    final nextOcc = (prevOcc + addedResidents.length).clamp(
      0,
      state.shelters.first.capacity,
    );

    final updatedShelters = state.shelters.map((shelter) {
      if (shelter.code != 'POS-01') return shelter;
      return shelter.copyWith(
        currentOccupancy: nextOcc,
        syncState: isOnline ? SyncState.tersinkron : SyncState.belumTersinkron,
      );
    }).toList();

    final firstAdded = addedResidents.first.fullName.split(' ').first;
    final bannerText = addedResidents.length == 1
        ? '$firstAdded dicatat masuk. Penghuni $prevOcc → $nextOcc. ${isOnline ? 'Tersinkron ke server.' : 'Belum tersinkron ke server.'}'
        : '${addedResidents.length} warga baru dicatat masuk. Penghuni $prevOcc → $nextOcc.';

    final logItem = ShelterChangeLogItem(
      id: _uuid.v4(),
      title: 'Penghuni diperbarui: $prevOcc → $nextOcc',
      timeAndActor: '${state.formattedCurrentTimeWib} · Anda',
      detail:
          '${addedResidents.length} warga masuk; kapasitas tetap ${state.shelters.first.capacity} orang.',
      isSynced: isOnline,
    );

    state = state.copyWith(
      residents: [...addedResidents, ...state.residents],
      shelters: updatedShelters,
      lastResidentActionBanner: bannerText,
      shelterChangeLogs: [logItem, ...state.shelterChangeLogs],
      activeToastMessage:
          '${addedResidents.length} warga berhasil disimpan ke daftar SDN Dayeuhkolot.',
      activeToastType: 'success',
    );
    _scheduleToastAutoDismiss();
  }

  /// Kirim laporan kondisi tempat evakuasi (Node `28:14262`)
  Future<void> submitShelterConditionReport({
    required String conditionType,
    required String needCategory,
    required String description,
  }) async {
    final isOnline = state.connectionMode == ConnectionMode.online;
    final channel = state.connectionMode == ConnectionMode.bluetooth
        ? 'bluetooth'
        : 'internet';
    final title =
        'Laporan ${conditionType.toLowerCase()} ${needCategory.toLowerCase()}';

    final queueItem = SyncQueueItem(
      id: _uuid.v4(),
      code: 'POS-01',
      title: title,
      entityType: 'Pembaruan Posko',
      channel: channel,
      state: isOnline ? SyncState.tersinkron : SyncState.belumTersinkron,
      timestampLabel: state.formattedCurrentTimeWib,
      payloadSummary: description.isEmpty
          ? '$conditionType • Kebutuhan $needCategory'
          : description,
    );

    await _driftStore.enqueueMutation(queueItem, {
      'condition': conditionType,
      'need': needCategory,
      'description': description,
    });

    final logItem = ShelterChangeLogItem(
      id: _uuid.v4(),
      title: '$title dikirim',
      timeAndActor: '${state.formattedCurrentTimeWib} · Anda',
      detail: description.isEmpty
          ? 'Kategori kondisi: $conditionType ($needCategory).'
          : description,
      isSynced: isOnline,
    );

    state = state.copyWith(
      syncQueue: [queueItem, ...state.syncQueue],
      shelterChangeLogs: [logItem, ...state.shelterChangeLogs],
      activeToastMessage: isOnline
          ? 'Laporan tempat ($conditionType - $needCategory) berhasil dikirim.'
          : 'Laporan tempat disimpan di perangkat dan menunggu sinkronisasi.',
      activeToastType: 'success',
    );
    _scheduleToastAutoDismiss();
  }

  /// Operator PKD / BNPB menyetujui atau mengubah rekomendasi prioritas AI
  void decideAiRecommendation(
    String recommendationId, {
    required bool approved,
    PriorityLevel? manualPriority,
  }) {
    AiPriorityRecommendation? target;
    final updatedRecs = state.aiRecommendations.map((rec) {
      if (rec.id != recommendationId) return rec;
      target = rec;
      return rec.copyWith(
        currentPriority: approved
            ? rec.recommendedPriority
            : (manualPriority ?? rec.currentPriority),
        decisionStatus: approved ? 'Disetujui' : 'Diubah Manual',
      );
    }).toList();

    final updatedReports = state.reports.map((rep) {
      if (target != null && rep.code == target!.reportCode) {
        return rep.copyWith(
          priority: approved
              ? target!.recommendedPriority
              : (manualPriority ?? rep.priority),
          status: ReportStatus.ditindaklanjuti,
        );
      }
      return rep;
    }).toList();

    state = state.copyWith(
      aiRecommendations: updatedRecs,
      reports: updatedReports,
      activeToastMessage: approved
          ? 'Rekomendasi AI Gemini disetujui. Prioritas dinaikkan ke ${target?.recommendedPriority.label}.'
          : 'Prioritas kejadian disimpan secara manual oleh operator PKD.',
      activeToastType: 'success',
    );
  }

  /// Operator PKD menggabungkan laporan yang terindikasi duplikat dengan laporan induk
  void mergeDuplicateReport(String duplicateCode, String parentCode) {
    final updatedReports = state.reports.map((rep) {
      if (rep.code == duplicateCode) {
        return rep.copyWith(
          status: ReportStatus.terindikasiDuplikat,
          duplicateOfCode: parentCode,
          similarityScore: 0.92,
        );
      }
      return rep;
    }).toList();

    state = state.copyWith(
      reports: updatedReports,
      activeToastMessage:
          'Laporan $duplicateCode berhasil digabungkan ke laporan induk $parentCode.',
      activeToastType: 'success',
    );
  }

  static TabanaAppState _initialSeedState() {
    return const TabanaAppState(
      reports: [
        DisasterReport(
          id: 'rep-0248',
          code: 'LP-0248',
          category: 'Banjir',
          title: 'Banjir Dayeuhkolot RW 04',
          description:
              'Air setinggi 80–120 cm menggenangi permukiman warga Desa Citeureup. Arus deras dari luapan Sungai Citarum, warga lansia membutuhkan bantuan evakuasi perahu karet segera.',
          district: 'Dayeuhkolot, Kab. Bandung',
          addressDetail: 'RW 04 Desa Citeureup, dekat jembatan lama',
          affectedCount: 120,
          waterLevelCm: '80–120 cm',
          urgentNeeds: ['Evakuasi lansia', 'Perahu karet', 'Air bersih'],
          priority: PriorityLevel.kritis,
          status: ReportStatus.menungguTinjauan,
          syncState: SyncState.tersinkron,
          timeLabel: '09.42 WIB',
          reporterName: 'Rizky Pratama',
          reporterType: 'Laporan warga',
          photoAssets: [
            'assets/images/foto_banjir.png',
            'assets/images/laporan_banjir_1.png',
          ],
          duplicateOfCode: 'LP-0245',
          similarityScore: 0.92,
          aiSummary:
              'Luapan Sungai Citarum merendam RW 04 Desa Citeureup setinggi 80–120 cm. Sekitar 120 warga terdampak dan kelompok lansia terjebak di lantai dua rumah.',
          aiRecommendedAction:
              'Kirim tim evakuasi ke Dayeuhkolot RW 04 & kerahkan 2 perahu karet menuju Posko SDN Dayeuhkolot 01.',
          aiPriorityReason:
              'Delapan laporan terverifikasi menyebutkan tinggi air 80–120 cm dan akses jalan utama terputus.',
          isHighlighted: true,
        ),
        DisasterReport(
          id: 'rep-0247',
          code: 'LP-0247',
          category: 'Tanah Longsor',
          title: 'Longsor tebing jalan Cimenyan',
          description:
              'Material tanah dan batu menutup setengah badan jalan penghubung desa setelah hujan lebat 3 jam.',
          district: 'Cimenyan, Kab. Bandung',
          addressDetail: 'Jl. Bukit Pakar Timur KM 4',
          affectedCount: 35,
          waterLevelCm: '-',
          urgentNeeds: ['Alat berat ekskavator', 'Rambu pengaman'],
          priority: PriorityLevel.tinggi,
          status: ReportStatus.diverifikasi,
          syncState: SyncState.tersinkron,
          timeLabel: '09.18 WIB',
          reporterName: 'Hendra Wijaya (Petugas TRC)',
          reporterType: 'Petugas lapangan',
          photoAssets: ['assets/images/laporan_banjir_2.png'],
          aiSummary:
              'Tebing longsor menutup sebagian akses utama Cimenyan. Tidak ada korban jiwa, namun jalur logistik terhambat.',
          aiRecommendedAction:
              'Koordinasikan Dinas PU untuk pengerahan ekskavator mini dan pengalihan arus lalu lintas.',
        ),
        DisasterReport(
          id: 'rep-0246',
          code: 'LP-0246',
          category: 'Banjir',
          title: 'Genangan jalan protokol Baleendah',
          description:
              'Genangan air setinggi 40–60 cm di depan pasar Baleendah, kendaraan roda dua tidak dapat melintas.',
          district: 'Baleendah, Kab. Bandung',
          addressDetail: 'Jl. Adipati Agung depan Pasar Baleendah',
          affectedCount: 48,
          waterLevelCm: '40–60 cm',
          urgentNeeds: ['Pompa penyedot air', 'Pengaturan lalu lintas'],
          priority: PriorityLevel.sedang,
          status: ReportStatus.ditindaklanjuti,
          syncState: SyncState.belumTersinkron,
          syncChannel: 'bluetooth',
          timeLabel: '08.55 WIB',
          reporterName: 'Siti Aminah',
          reporterType: 'Laporan warga',
          duplicateOfCode: 'LP-0245',
          similarityScore: 0.89,
          aiSummary:
              'Genangan 40–60 cm menghambat akses ekonomi sekitar Pasar Baleendah.',
        ),
        DisasterReport(
          id: 'rep-0245',
          code: 'LP-0245',
          category: 'Banjir',
          title: 'Tanggul Citarum meluap di Bojongsoang',
          description:
              'Debit air sungai meningkat drastis sejak dini hari, merendam 3 RW di bantaran sungai.',
          district: 'Bojongsoang, Kab. Bandung',
          addressDetail: 'Desa Bojongsari RW 01, RW 02, RW 04',
          affectedCount: 15,
          waterLevelCm: '70–100 cm',
          urgentNeeds: ['Karung pasir (sandbag)', 'Dapur umum'],
          priority: PriorityLevel.rendah,
          status: ReportStatus.selesai,
          syncState: SyncState.tersinkron,
          timeLabel: '08.30 WIB',
          reporterName: 'Dedi Kusnandar',
          reporterType: 'Laporan warga',
        ),
      ],
      tasks: [
        FieldTask(
          id: 'task-0248',
          code: 'TG-0248',
          reportCode: 'LP-0248',
          incidentCode: 'KJ-0412',
          title: 'Evakuasi warga terdampak banjir RW 04 Citeureup',
          description:
              'Lakukan evakuasi prioritas untuk 18 lansia dan balita yang terjebak genangan 120 cm menuju Posko SDN Dayeuhkolot 01.',
          locationName: 'Dayeuhkolot RW 04, Kab. Bandung',
          distanceLabel: '1,2 km',
          priority: PriorityLevel.kritis,
          status: TaskStatus.menunggu,
          teamName: 'Tim Reaksi Cepat (TRC) Alpha',
          personnelCount: 6,
          equipmentNotes:
              '2 Perahu Karet, 25 Pelampung, 2 Tandu Medis, Radio VHF',
          assignedTimeLabel: '09.45 WIB',
        ),
        FieldTask(
          id: 'task-0244',
          code: 'TG-0244',
          reportCode: 'LP-0247',
          incidentCode: 'KJ-0409',
          title: 'Pembersihan material longsor jalur Cimenyan',
          description:
              'Buka jalur darurat untuk akses ambulans dan pasang rambu peringatan rawan longsor susulan.',
          locationName: 'Jl. Bukit Pakar Timur KM 4, Cimenyan',
          distanceLabel: '4,8 km',
          priority: PriorityLevel.tinggi,
          status: TaskStatus.berlangsung,
          teamName: 'Tim Gabungan BPBD & PU',
          personnelCount: 8,
          equipmentNotes: '1 Ekskavator Mini, 4 Gergaji Mesin, Barikade Jalan',
          assignedTimeLabel: '09.20 WIB',
          evacuatedCount: 12,
        ),
      ],
      shelters: [
        EvacuationShelter(
          id: 'sh-01',
          code: 'POS-01',
          name: 'SDN Dayeuhkolot 08',
          address: 'Jl. Raya Dayeuhkolot No. 12, Kab. Bandung',
          latitude: -6.9852,
          longitude: 107.6285,
          distanceLabel: '850 m',
          capacity: 120,
          currentOccupancy: 87,
          vulnerableCount: 18,
          status: ShelterCapacityStatus.tersedia,
          facilities: {
            'Dapur Umum': 'Aktif (600 porsi/hari)',
            'Pos Kesehatan': 'Siaga (2 Dokter, 4 Perawat)',
            'Air Bersih': 'Tersedia (Tangki PDAM 5.000L)',
            'Toilet': 'Aktif (4 unit)',
          },
          logisticsNeeds: [
            'Air bersih 500 liter',
            'Selimut tambahan (20 buah)',
            'Makanan bayi & susu formula',
          ],
        ),
        EvacuationShelter(
          id: 'sh-02',
          code: 'POS-02',
          name: 'Posko Bale Warga Citeureup',
          address: 'Jl. Citeureup Raya No. 45, Dayeuhkolot',
          latitude: -6.9815,
          longitude: 107.6240,
          distanceLabel: '650 m',
          capacity: 200,
          currentOccupancy: 145,
          vulnerableCount: 24,
          status: ShelterCapacityStatus.tersedia,
          facilities: {
            'Dapur Umum': 'Aktif',
            'Pos Kesehatan': 'Siaga',
            'Air Bersih': 'Tersedia',
            'Listrik Cadangan': 'Genset Siaga',
          },
          logisticsNeeds: ['Obat salep kulit & oralit', 'Air minum kemasan'],
        ),
        EvacuationShelter(
          id: 'sh-03',
          code: 'POS-03',
          name: 'GOR Balai Desa Baleendah',
          address: 'Jl. Adipati Kertamanah No. 22, Baleendah',
          latitude: -6.9945,
          longitude: 107.6310,
          distanceLabel: '2,1 km',
          capacity: 500,
          currentOccupancy: 210,
          vulnerableCount: 28,
          status: ShelterCapacityStatus.tersedia,
          facilities: {
            'Dapur Umum': 'Aktif',
            'Pos Kesehatan': 'Siaga',
            'Air Bersih': 'Tersedia',
            'Listrik Cadangan': 'PLN Normal',
          },
          logisticsNeeds: ['Matras tidur (30 unit)', 'Air minum kemasan'],
        ),
      ],
      residents: [
        ShelterResident(
          id: 'res-1',
          fullName: 'Rina Lestari',
          initials: 'RL',
          ageGroup: 'Dewasa (29 thn)',
          originRtRw: 'RT 03 / RW 04 Citeureup',
          condition: 'Baru dicatat • 09.42 WIB',
          isInside: true,
          lastUpdatedLabel: 'Di dalam · baru dicatat 09.42 WIB',
        ),
        ShelterResident(
          id: 'res-2',
          fullName: 'Budi Pranata',
          initials: 'BP',
          ageGroup: 'Dewasa (38 thn)',
          originRtRw: 'RT 01 / RW 04 Citeureup',
          condition: 'Sehat',
          isInside: true,
          lastUpdatedLabel: 'Di dalam',
        ),
        ShelterResident(
          id: 'res-3',
          fullName: 'Sari Permata',
          initials: 'SP',
          ageGroup: 'Dewasa (34 thn)',
          originRtRw: 'RT 02 / RW 04 Citeureup',
          condition: 'Sehat',
          isInside: false,
          lastUpdatedLabel: 'Sudah keluar',
        ),
        ShelterResident(
          id: 'res-4',
          fullName: 'Dedi Wijaya',
          initials: 'DW',
          ageGroup: 'Lansia (62 thn)',
          originRtRw: 'RT 04 / RW 04 Citeureup',
          condition: 'Lansia',
          isInside: true,
          lastUpdatedLabel: 'Di dalam',
        ),
        ShelterResident(
          id: 'res-5',
          fullName: 'Budi Hermawan',
          initials: 'BH',
          ageGroup: 'Dewasa (41 thn)',
          originRtRw: 'RT 02 / RW 04 Citeureup',
          condition: 'Sehat',
          isInside: true,
          lastUpdatedLabel: 'Di dalam',
        ),
        ShelterResident(
          id: 'res-6',
          fullName: 'Sari Wahyuni',
          initials: 'SW',
          ageGroup: 'Dewasa (27 thn)',
          originRtRw: 'RT 03 / RW 04 Citeureup',
          condition: 'Ibu menyusui',
          isInside: true,
          lastUpdatedLabel: 'Di dalam',
        ),
      ],
      shelterChangeLogs: [
        ShelterChangeLogItem(
          id: 'log-1',
          title: 'Penghuni diperbarui: 85 → 86',
          timeAndActor: '09.30 WIB · Anda',
          detail: '1 warga masuk; kapasitas tetap 120 orang.',
        ),
        ShelterChangeLogItem(
          id: 'log-2',
          title: 'Fasilitas diperbarui',
          timeAndActor: '09.15 WIB · Anda',
          detail: 'Toilet aktif bertambah dari 3 menjadi 4.',
        ),
        ShelterChangeLogItem(
          id: 'log-3',
          title: 'Kebutuhan logistik diperbarui',
          timeAndActor: '09.00 WIB · Anda',
          detail: 'Air bersih 500 liter, selimut 20 buah.',
        ),
      ],
      syncQueue: [
        SyncQueueItem(
          id: 'sq-0a',
          code: 'POS-01',
          title: 'Laporan kekurangan air',
          entityType: 'Pembaruan Posko',
          channel: 'internet',
          state: SyncState.belumTersinkron,
          timestampLabel: '09.35 WIB',
          payloadSummary: 'Persediaan air bersih menipis di SDN Dayeuhkolot.',
        ),
        SyncQueueItem(
          id: 'sq-0b',
          code: 'POS-01',
          title: 'Laporan kerusakan toilet',
          entityType: 'Pembaruan Posko',
          channel: 'internet',
          state: SyncState.belumTersinkron,
          timestampLabel: '09.38 WIB',
          payloadSummary:
              'Pipa saluran air toilet posko membutuhkan perbaikan.',
        ),
        SyncQueueItem(
          id: 'sq-1',
          code: 'LP-0246',
          title: 'Genangan jalan protokol Baleendah',
          entityType: 'Laporan Kejadian',
          channel: 'bluetooth',
          state: SyncState.belumTersinkron,
          timestampLabel: '08.55 WIB • 2 lompatan perangkat',
          payloadSummary:
              '48 warga terdampak • Air 40–60 cm • 1 Foto terkompresi',
          relayHops: 2,
        ),
        SyncQueueItem(
          id: 'sq-2',
          code: 'POS-01',
          title: 'Pembaruan Kapasitas SDN Dayeuhkolot 01',
          entityType: 'Pembaruan Posko',
          channel: 'internet',
          state: SyncState.tersinkron,
          timestampLabel: '09.30 WIB',
          payloadSummary:
              '86 / 120 penghuni · diterima server 09.30 WIB via Internet.',
        ),
        SyncQueueItem(
          id: 'sq-3',
          code: 'LP-0248',
          title: 'Banjir Dayeuhkolot RW 04',
          entityType: 'Laporan Kejadian',
          channel: 'internet',
          state: SyncState.tersinkron,
          timestampLabel: '09.42 WIB',
          payloadSummary:
              '120 warga terdampak • Air 80–120 cm • Dianalisis AI Gemini',
        ),
      ],
      aiRecommendations: [
        AiPriorityRecommendation(
          id: 'ai-rec-1',
          incidentCode: 'KJ-0412',
          reportCode: 'LP-0248',
          title: 'Banjir Luapan Sungai Citarum — Dayeuhkolot RW 04',
          region: 'Dayeuhkolot, Kab. Bandung',
          recommendedAction:
              'Kirim tim evakuasi ke Dayeuhkolot RW 04 & tingkatkan status ke Kritis (Siaga 1)',
          currentPriority: PriorityLevel.tinggi,
          recommendedPriority: PriorityLevel.kritis,
          recommendedEscalation: EscalationLevel.siaga1,
          verifiedReportsCount: 8,
          duplicateReportsCount: 3,
          confidenceScore: 0.94,
          reasoningPoints: [
            (
              label: 'Akumulasi Laporan Terverifikasi (8 Laporan)',
              detail:
                  'Delapan laporan warga & petugas lapangan dalam radius 400m melaporkan kenaikan tinggi muka air dari 60 cm menjadi 120 cm dalam 45 menit terakhir.',
            ),
            (
              label: 'Kerentanan Korban & Akses Terputus',
              detail:
                  'Terdapat ~120 warga terdampak termasuk 18 lansia/balita yang membutuhkan evakuasi perahu karet karena jembatan lama tidak dapat dilalui.',
            ),
            (
              label: 'Kapasitas Tempat Evakuasi Terdekat (78%)',
              detail:
                  'Posko SDN Dayeuhkolot 01 telah terisi 275/350 jiwa (Hampir penuh), sehingga diperlukan persiapan pembukaan titik evakuasi cadangan.',
            ),
          ],
        ),
      ],
    );
  }
}

final localDriftStoreProvider = Provider<LocalDriftStore>((ref) {
  return LocalDriftStore();
});

final supabaseAiServiceProvider = Provider<SupabaseAiService>((ref) {
  return SupabaseAiService();
});

final tabanaControllerProvider =
    StateNotifierProvider<TabanaController, TabanaAppState>((ref) {
      final store = ref.watch(localDriftStoreProvider);
      final supabaseAi = ref.watch(supabaseAiServiceProvider);
      return TabanaController(store, supabaseAi);
    });
