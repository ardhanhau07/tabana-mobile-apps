/// Model domain utama sistem Tabana (Offline-first SQLite/Drift & Supabase)
library;

enum UserRole {
  warga('Warga / Pelapor'),
  petugas('Petugas Lapangan'),
  pengelola('Pengelola Evakuasi'),
  designSystem('Pustaka Komponen');

  final String label;
  const UserRole(this.label);
}

enum PriorityLevel {
  rendah('Rendah'),
  sedang('Sedang'),
  tinggi('Tinggi'),
  kritis('Kritis');

  final String label;
  const PriorityLevel(this.label);

  static PriorityLevel fromString(String value) {
    return PriorityLevel.values.firstWhere(
      (e) => e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => PriorityLevel.sedang,
    );
  }
}

enum EscalationLevel {
  siaga4('Siaga 4'),
  siaga3('Siaga 3'),
  siaga2('Siaga 2'),
  siaga1('Siaga 1');

  final String label;
  const EscalationLevel(this.label);
}

enum ReportStatus {
  menungguTinjauan('Menunggu Tinjauan'),
  diverifikasi('Diverifikasi'),
  terindikasiDuplikat('Terindikasi Duplikat'),
  ditindaklanjuti('Ditindaklanjuti'),
  ditolak('Ditolak'),
  selesai('Selesai');

  final String label;
  const ReportStatus(this.label);
}

enum SyncState {
  tersinkron('Tersinkron'),
  belumTersinkron('Belum tersinkron'),
  sedangSinkron('Menyinkronkan...'),
  gagal('Gagal sinkron');

  final String label;
  const SyncState(this.label);
}

enum ConnectionMode {
  online('Online'),
  offline('Offline'),
  bluetooth('Bluetooth');

  final String label;
  const ConnectionMode(this.label);
}

enum TaskStatus {
  menunggu('Menunggu'),
  diterima('Diterima'),
  berlangsung('Berlangsung'),
  ditolak('Ditolak'),
  selesai('Selesai');

  final String label;
  const TaskStatus(this.label);
}

enum ShelterCapacityStatus {
  tersedia('Tersedia'),
  hampirPenuh('Hampir penuh'),
  penuh('Penuh');

  final String label;
  const ShelterCapacityStatus(this.label);
}

class DisasterReport {
  final String id;
  final String code;
  final String category; // Banjir, Kebakaran, Tanah Longsor, Gempa Bumi
  final String title;
  final String description;
  final String district;
  final String addressDetail;
  final double latitude;
  final double longitude;
  final int affectedCount;
  final String waterLevelCm;
  final List<String> urgentNeeds;
  final PriorityLevel priority;
  final ReportStatus status;
  final SyncState syncState;
  final String syncChannel; // 'internet' | 'bluetooth'
  final String timeLabel;
  final String reporterName;
  final String reporterType;
  final List<String> photoAssets;
  final String? duplicateOfCode;
  final double? similarityScore;
  final String? aiSummary;
  final String? aiRecommendedAction;
  final String? aiPriorityReason;
  final bool isHighlighted;

  const DisasterReport({
    required this.id,
    required this.code,
    required this.category,
    required this.title,
    required this.description,
    required this.district,
    required this.addressDetail,
    this.latitude = -6.9889,
    this.longitude = 107.6261,
    required this.affectedCount,
    this.waterLevelCm = '80–120 cm',
    this.urgentNeeds = const ['Evakuasi lansia', 'Perahu karet', 'Air bersih'],
    required this.priority,
    required this.status,
    this.syncState = SyncState.tersinkron,
    this.syncChannel = 'internet',
    required this.timeLabel,
    this.reporterName = 'Ahmad Fauzi',
    this.reporterType = 'Laporan warga',
    this.photoAssets = const ['assets/images/foto_banjir.png'],
    this.duplicateOfCode,
    this.similarityScore,
    this.aiSummary,
    this.aiRecommendedAction,
    this.aiPriorityReason,
    this.isHighlighted = false,
  });

  DisasterReport copyWith({
    PriorityLevel? priority,
    ReportStatus? status,
    SyncState? syncState,
    String? syncChannel,
    String? duplicateOfCode,
    double? similarityScore,
    String? aiSummary,
    String? aiRecommendedAction,
    String? aiPriorityReason,
    bool? isHighlighted,
  }) {
    return DisasterReport(
      id: id,
      code: code,
      category: category,
      title: title,
      description: description,
      district: district,
      addressDetail: addressDetail,
      latitude: latitude,
      longitude: longitude,
      affectedCount: affectedCount,
      waterLevelCm: waterLevelCm,
      urgentNeeds: urgentNeeds,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      syncState: syncState ?? this.syncState,
      syncChannel: syncChannel ?? this.syncChannel,
      timeLabel: timeLabel,
      reporterName: reporterName,
      reporterType: reporterType,
      photoAssets: photoAssets,
      duplicateOfCode: duplicateOfCode ?? this.duplicateOfCode,
      similarityScore: similarityScore ?? this.similarityScore,
      aiSummary: aiSummary ?? this.aiSummary,
      aiRecommendedAction: aiRecommendedAction ?? this.aiRecommendedAction,
      aiPriorityReason: aiPriorityReason ?? this.aiPriorityReason,
      isHighlighted: isHighlighted ?? this.isHighlighted,
    );
  }
}

class FieldTask {
  final String id;
  final String code;
  final String reportCode;
  final String incidentCode;
  final String title;
  final String description;
  final String locationName;
  final String distanceLabel;
  final PriorityLevel priority;
  final TaskStatus status;
  final SyncState syncState;
  final String teamName;
  final int personnelCount;
  final String equipmentNotes;
  final String assignedTimeLabel;
  final String? fieldResultNotes;
  final int evacuatedCount;

  const FieldTask({
    required this.id,
    required this.code,
    required this.reportCode,
    required this.incidentCode,
    required this.title,
    required this.description,
    required this.locationName,
    this.distanceLabel = '1,2 km',
    required this.priority,
    required this.status,
    this.syncState = SyncState.tersinkron,
    required this.teamName,
    required this.personnelCount,
    required this.equipmentNotes,
    required this.assignedTimeLabel,
    this.fieldResultNotes,
    this.evacuatedCount = 0,
  });

  FieldTask copyWith({
    TaskStatus? status,
    SyncState? syncState,
    String? fieldResultNotes,
    int? evacuatedCount,
  }) {
    return FieldTask(
      id: id,
      code: code,
      reportCode: reportCode,
      incidentCode: incidentCode,
      title: title,
      description: description,
      locationName: locationName,
      distanceLabel: distanceLabel,
      priority: priority,
      status: status ?? this.status,
      syncState: syncState ?? this.syncState,
      teamName: teamName,
      personnelCount: personnelCount,
      equipmentNotes: equipmentNotes,
      assignedTimeLabel: assignedTimeLabel,
      fieldResultNotes: fieldResultNotes ?? this.fieldResultNotes,
      evacuatedCount: evacuatedCount ?? this.evacuatedCount,
    );
  }
}

class EvacuationShelter {
  final String id;
  final String code;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String distanceLabel;
  final int capacity;
  final int currentOccupancy;
  final int vulnerableCount;
  final ShelterCapacityStatus status;
  final Map<String, String> facilities;
  final List<String> logisticsNeeds;
  final SyncState syncState;

  const EvacuationShelter({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    this.latitude = -6.9852,
    this.longitude = 107.6285,
    this.distanceLabel = '850 m',
    required this.capacity,
    required this.currentOccupancy,
    required this.vulnerableCount,
    required this.status,
    required this.facilities,
    required this.logisticsNeeds,
    this.syncState = SyncState.tersinkron,
  });

  EvacuationShelter copyWith({
    int? currentOccupancy,
    int? vulnerableCount,
    ShelterCapacityStatus? status,
    Map<String, String>? facilities,
    SyncState? syncState,
  }) {
    return EvacuationShelter(
      id: id,
      code: code,
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      distanceLabel: distanceLabel,
      capacity: capacity,
      currentOccupancy: currentOccupancy ?? this.currentOccupancy,
      vulnerableCount: vulnerableCount ?? this.vulnerableCount,
      status: status ?? this.status,
      facilities: facilities ?? this.facilities,
      logisticsNeeds: logisticsNeeds,
      syncState: syncState ?? this.syncState,
    );
  }
}

class ShelterChangeLogItem {
  final String id;
  final String title;
  final String timeAndActor;
  final String detail;
  final bool isSynced;

  const ShelterChangeLogItem({
    required this.id,
    required this.title,
    required this.timeAndActor,
    required this.detail,
    this.isSynced = true,
  });
}

class ShelterResident {
  final String id;
  final String fullName;
  final String initials;
  final String ageGroup;
  final String originRtRw;
  final String condition;
  final bool isInside;
  final String lastUpdatedLabel;

  const ShelterResident({
    required this.id,
    required this.fullName,
    required this.initials,
    required this.ageGroup,
    required this.originRtRw,
    required this.condition,
    required this.isInside,
    required this.lastUpdatedLabel,
  });

  ShelterResident copyWith({bool? isInside, String? lastUpdatedLabel}) {
    return ShelterResident(
      id: id,
      fullName: fullName,
      initials: initials,
      ageGroup: ageGroup,
      originRtRw: originRtRw,
      condition: condition,
      isInside: isInside ?? this.isInside,
      lastUpdatedLabel: lastUpdatedLabel ?? this.lastUpdatedLabel,
    );
  }
}

class SyncQueueItem {
  final String id;
  final String code;
  final String title;
  final String
  entityType; // 'Laporan Kejadian', 'Pembaruan Posko', 'Hasil Tugas'
  final String channel; // 'internet' | 'bluetooth'
  final SyncState state;
  final String timestampLabel;
  final String payloadSummary;
  final int relayHops;

  const SyncQueueItem({
    required this.id,
    required this.code,
    required this.title,
    required this.entityType,
    required this.channel,
    required this.state,
    required this.timestampLabel,
    required this.payloadSummary,
    this.relayHops = 0,
  });

  SyncQueueItem copyWith({
    SyncState? state,
    String? channel,
    String? timestampLabel,
  }) {
    return SyncQueueItem(
      id: id,
      code: code,
      title: title,
      entityType: entityType,
      channel: channel ?? this.channel,
      state: state ?? this.state,
      timestampLabel: timestampLabel ?? this.timestampLabel,
      payloadSummary: payloadSummary,
      relayHops: relayHops,
    );
  }
}

class AiPriorityRecommendation {
  final String id;
  final String incidentCode;
  final String reportCode;
  final String title;
  final String region;
  final String recommendedAction;
  final PriorityLevel currentPriority;
  final PriorityLevel recommendedPriority;
  final EscalationLevel recommendedEscalation;
  final int verifiedReportsCount;
  final int duplicateReportsCount;
  final double confidenceScore;
  final List<({String label, String detail})> reasoningPoints;
  final String
  decisionStatus; // 'Menunggu Keputusan', 'Disetujui', 'Diubah Manual'

  const AiPriorityRecommendation({
    required this.id,
    required this.incidentCode,
    required this.reportCode,
    required this.title,
    required this.region,
    required this.recommendedAction,
    required this.currentPriority,
    required this.recommendedPriority,
    required this.recommendedEscalation,
    required this.verifiedReportsCount,
    required this.duplicateReportsCount,
    required this.confidenceScore,
    required this.reasoningPoints,
    this.decisionStatus = 'Menunggu Keputusan',
  });

  AiPriorityRecommendation copyWith({
    PriorityLevel? currentPriority,
    PriorityLevel? recommendedPriority,
    String? decisionStatus,
  }) {
    return AiPriorityRecommendation(
      id: id,
      incidentCode: incidentCode,
      reportCode: reportCode,
      title: title,
      region: region,
      recommendedAction: recommendedAction,
      currentPriority: currentPriority ?? this.currentPriority,
      recommendedPriority: recommendedPriority ?? this.recommendedPriority,
      recommendedEscalation: recommendedEscalation,
      verifiedReportsCount: verifiedReportsCount,
      duplicateReportsCount: duplicateReportsCount,
      confidenceScore: confidenceScore,
      reasoningPoints: reasoningPoints,
      decisionStatus: decisionStatus ?? this.decisionStatus,
    );
  }
}
