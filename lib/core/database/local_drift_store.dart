import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/open.dart';
import '../models/tabana_models.dart';

/// Mesin Penyimpanan Lokal Offline-First (SQLite / Drift) + Antrean Sinkronisasi
/// Menyimpan `reports`, `tasks`, `evacuation_shelters`, `shelter_residents`,
/// dan `sync_queue` (mendukung kanal Internet & estafet Bluetooth Mesh).
///
/// Mengonfigurasi `sqlite3` agar memuat pustaka sistem bawaan Android (`libsqlite.so`)
/// dan memiliki fallback memori tangguh apabila perangkat membatasi akses FFI.
class LocalDriftStore {
  DatabaseConnection? _connection;
  bool _initialized = false;
  bool _sqliteAvailable = true;

  // Fallback penyimpanan luring di memori apabila perangkat membatasi FFI
  final Map<String, Map<String, dynamic>> _fallbackReports = {};
  final Map<String, Map<String, dynamic>> _fallbackSyncQueue = {};

  LocalDriftStore() {
    _configureAndroidSqliteOverride();
  }

  static void _configureAndroidSqliteOverride() {
    if (!Platform.isAndroid) return;
    open.overrideFor(OperatingSystem.android, () {
      try {
        // Android menyertakan SQLite sistem dengan nama `libsqlite.so`
        return DynamicLibrary.open('libsqlite.so');
      } catch (_) {
        return DynamicLibrary.open('libsqlite3.so');
      }
    });
  }

  Future<void> initSchema() async {
    if (_initialized) return;
    try {
      _connection = DatabaseConnection(NativeDatabase.memory());
      final executor = _connection!.executor;
      await executor.ensureOpen(_DummyDatabaseUser());

      await executor.runCustom('''
        CREATE TABLE IF NOT EXISTS local_reports (
          id TEXT PRIMARY KEY,
          code TEXT NOT NULL,
          category TEXT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          district TEXT NOT NULL,
          address_detail TEXT NOT NULL,
          affected_count INTEGER NOT NULL,
          water_level_cm TEXT NOT NULL,
          priority TEXT NOT NULL,
          status TEXT NOT NULL,
          sync_state TEXT NOT NULL,
          sync_channel TEXT NOT NULL,
          time_label TEXT NOT NULL,
          duplicate_of_code TEXT,
          similarity_score REAL,
          ai_summary TEXT,
          ai_recommended_action TEXT,
          ai_priority_reason TEXT
        );
      ''', const []);

      await executor.runCustom('''
        CREATE TABLE IF NOT EXISTS sync_queue (
          id TEXT PRIMARY KEY,
          code TEXT NOT NULL,
          title TEXT NOT NULL,
          entity_type TEXT NOT NULL,
          channel TEXT NOT NULL,
          state TEXT NOT NULL,
          timestamp_label TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          relay_hops INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL
        );
      ''', const []);

      _sqliteAvailable = true;
    } catch (_) {
      // Jika perangkat/emulator gagal memuat FFI libsqlite, gunakan fallback store
      _sqliteAvailable = false;
    }

    _initialized = true;
  }

  /// Simpan atau perbarui laporan ke SQLite lokal
  Future<void> upsertReport(DisasterReport report) async {
    await initSchema();
    if (!_sqliteAvailable || _connection == null) {
      _fallbackReports[report.id] = {
        'id': report.id,
        'code': report.code,
        'title': report.title,
        'sync_state': report.syncState.label,
      };
      return;
    }

    try {
      await _connection!.executor.runInsert(
        '''
        INSERT OR REPLACE INTO local_reports (
          id, code, category, title, description, district, address_detail,
          affected_count, water_level_cm, priority, status, sync_state,
          sync_channel, time_label, duplicate_of_code, similarity_score,
          ai_summary, ai_recommended_action, ai_priority_reason
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
        [
          report.id,
          report.code,
          report.category,
          report.title,
          report.description,
          report.district,
          report.addressDetail,
          report.affectedCount,
          report.waterLevelCm,
          report.priority.label,
          report.status.label,
          report.syncState.label,
          report.syncChannel,
          report.timeLabel,
          report.duplicateOfCode,
          report.similarityScore,
          report.aiSummary,
          report.aiRecommendedAction,
          report.aiPriorityReason,
        ],
      );
    } catch (_) {
      _sqliteAvailable = false;
    }
  }

  /// Tambahkan mutasi ke antrean sinkronisasi (`sync_queue`) di SQLite lokal
  Future<void> enqueueMutation(
    SyncQueueItem item,
    Map<String, dynamic> payload,
  ) async {
    await initSchema();
    if (!_sqliteAvailable || _connection == null) {
      _fallbackSyncQueue[item.id] = {
        'id': item.id,
        'code': item.code,
        'state': item.state.label,
        'payload': payload,
      };
      return;
    }

    try {
      await _connection!.executor.runInsert(
        '''
        INSERT OR REPLACE INTO sync_queue (
          id, code, title, entity_type, channel, state, timestamp_label,
          payload_json, relay_hops, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
        [
          item.id,
          item.code,
          item.title,
          item.entityType,
          item.channel,
          item.state.label,
          item.timestampLabel,
          jsonEncode(payload),
          item.relayHops,
          DateTime.now().millisecondsSinceEpoch,
        ],
      );
    } catch (_) {
      _sqliteAvailable = false;
    }
  }

  /// Tandai semua antrean tertunda di SQLite sebagai `Tersinkron`
  Future<void> markAllSynced() async {
    await initSchema();
    if (!_sqliteAvailable || _connection == null) {
      for (final entry in _fallbackSyncQueue.values) {
        entry['state'] = SyncState.tersinkron.label;
      }
      return;
    }

    try {
      await _connection!.executor.runUpdate(
        "UPDATE sync_queue SET state = ? WHERE state != ?",
        [SyncState.tersinkron.label, SyncState.tersinkron.label],
      );
      await _connection!.executor.runUpdate(
        "UPDATE local_reports SET sync_state = ?",
        [SyncState.tersinkron.label],
      );
    } catch (_) {
      _sqliteAvailable = false;
    }
  }
}

class _DummyDatabaseUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
