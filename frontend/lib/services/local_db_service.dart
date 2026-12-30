import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/campaign.dart';

class LocalDbService {
  Database? _db;

  static void initializeFfiIfNeeded() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> open({String? customPath}) async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    final dbPath = customPath ?? p.join(await getDatabasesPath(), 'fundora_local.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS campaigns (
            id INTEGER PRIMARY KEY,
            owner_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            goal_amount_cents INTEGER NOT NULL,
            raised_amount_cents INTEGER NOT NULL DEFAULT 0,
            currency TEXT NOT NULL DEFAULT 'USD',
            status TEXT NOT NULL DEFAULT 'active',
            created_at TEXT NOT NULL DEFAULT ''
          );
        ''');
      },
    );
    return _db!;
  }

  Future<void> upsertCampaigns(List<Campaign> campaigns) async {
    final db = await open();
    final batch = db.batch();
    for (final c in campaigns) {
      batch.insert(
        'campaigns',
        c.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Campaign>> getCampaigns() async {
    final db = await open();
    final rows = await db.query('campaigns', orderBy: 'id ASC');
    return rows.map(Campaign.fromJson).toList();
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
