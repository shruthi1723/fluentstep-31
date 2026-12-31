import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/lesson.dart';

/// Offline-first SQLite persistence layer with secure metadata storage.
class SqliteStorageService {
  static const _dbName = 'fluent_steps.db';
  static const _dbVersion = 1;

  static const _tableRecords = 'practice_records';
  static const _tableCompleted = 'completed_lessons';
  static const _tableSaved = 'saved_phrases';
  static const _tableMeta = 'app_meta';

  static const _secureKeySyncToken = 'fluent_sync_token';

  final Database _db;
  final FlutterSecureStorage _secureStorage;

  SqliteStorageService(this._db, [FlutterSecureStorage? secureStorage])
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static Future<SqliteStorageService> init() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    final db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableRecords (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lesson_id TEXT NOT NULL,
            lesson_title TEXT NOT NULL,
            score INTEGER NOT NULL,
            total INTEGER NOT NULL,
            xp_earned INTEGER NOT NULL,
            completed_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE $_tableCompleted (
            lesson_id TEXT PRIMARY KEY
          )
        ''');
        await db.execute('''
          CREATE TABLE $_tableSaved (
            phrase_id TEXT PRIMARY KEY
          )
        ''');
        await db.execute('''
          CREATE TABLE $_tableMeta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
    return SqliteStorageService(db);
  }

  Future<void> saveSyncToken(String token) =>
      _secureStorage.write(key: _secureKeySyncToken, value: token);

  Future<String?> readSyncToken() =>
      _secureStorage.read(key: _secureKeySyncToken);

  Future<void> clearSyncToken() =>
      _secureStorage.delete(key: _secureKeySyncToken);

  Future<int> getMetaInt(String key, {int defaultValue = 0}) async {
    final rows = await _db.query(
      _tableMeta,
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return defaultValue;
    return int.tryParse(rows.first['value'] as String? ?? '') ?? defaultValue;
  }

  Future<void> setMetaInt(String key, int value) async {
    await _db.insert(
      _tableMeta,
      {'key': key, 'value': value.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<String>> getCompletedLessonIds() async {
    final rows = await _db.query(_tableCompleted);
    return rows.map((r) => r['lesson_id'] as String).toSet();
  }

  Future<Set<String>> getSavedPhraseIds() async {
    final rows = await _db.query(_tableSaved);
    return rows.map((r) => r['phrase_id'] as String).toSet();
  }

  Future<List<PracticeRecord>> getHistory({int limit = 50}) async {
    final rows = await _db.query(
      _tableRecords,
      orderBy: 'completed_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (r) => PracticeRecord(
            lessonId: r['lesson_id'] as String,
            lessonTitle: r['lesson_title'] as String,
            score: r['score'] as int,
            total: r['total'] as int,
            xpEarned: r['xp_earned'] as int,
            completedAt: DateTime.tryParse(r['completed_at'] as String) ??
                DateTime.now(),
          ),
        )
        .toList();
  }

  Future<void> recordLessonCompletion(PracticeRecord record) async {
    await _db.transaction((txn) async {
      await txn.insert(_tableRecords, {
        'lesson_id': record.lessonId,
        'lesson_title': record.lessonTitle,
        'score': record.score,
        'total': record.total,
        'xp_earned': record.xpEarned,
        'completed_at': record.completedAt.toIso8601String(),
        'synced': 0,
      });
      await txn.insert(
        _tableCompleted,
        {'lesson_id': record.lessonId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    });
  }

  Future<void> toggleSavedPhrase(String phraseId) async {
    final existing = await _db.query(
      _tableSaved,
      where: 'phrase_id = ?',
      whereArgs: [phraseId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await _db.delete(
        _tableSaved,
        where: 'phrase_id = ?',
        whereArgs: [phraseId],
      );
    } else {
      await _db.insert(_tableSaved, {'phrase_id': phraseId});
    }
  }

  Future<void> clearHistory() async {
    await _db.transaction((txn) async {
      await txn.delete(_tableRecords);
      await txn.delete(_tableCompleted);
      await txn.insert(
        _tableMeta,
        {'key': 'xp', 'value': '0'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> close() => _db.close();
}
