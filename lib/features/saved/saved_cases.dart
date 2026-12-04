import 'dart:convert';

import 'package:drift/drift.dart';

import 'open_database.dart';

class SavedCases extends GeneratedDatabase {
  SavedCases([QueryExecutor? executor])
    : super(executor ?? openSavedDatabase());

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE favorites (uid TEXT NOT NULL, case_id TEXT NOT NULL, PRIMARY KEY(uid, case_id))',
      );
      await customStatement(
        'CREATE TABLE drafts (uid TEXT PRIMARY KEY, content TEXT NOT NULL)',
      );
    },
  );

  Future<Set<String>> favorites(String uid) async {
    final rows = await customSelect(
      'SELECT case_id FROM favorites WHERE uid = ?',
      variables: [Variable.withString(uid)],
    ).get();
    return rows.map((row) => row.read<String>('case_id')).toSet();
  }

  Future<void> setFavorite(String uid, String id, bool saved) =>
      customStatement(
        saved
            ? 'INSERT OR IGNORE INTO favorites (uid, case_id) VALUES (?, ?)'
            : 'DELETE FROM favorites WHERE uid = ? AND case_id = ?',
        [uid, id],
      );

  Future<Map<String, dynamic>?> loadDraft(String uid) async {
    final row = await customSelect(
      'SELECT content FROM drafts WHERE uid = ?',
      variables: [Variable.withString(uid)],
    ).getSingleOrNull();
    return row == null
        ? null
        : jsonDecode(row.read<String>('content')) as Map<String, dynamic>;
  }

  Future<void> saveDraft(String uid, Map<String, Object> content) =>
      customStatement(
        'INSERT OR REPLACE INTO drafts (uid, content) VALUES (?, ?)',
        [uid, jsonEncode(content)],
      );

  Future<void> clearDraft(String uid) =>
      customStatement('DELETE FROM drafts WHERE uid = ?', [uid]);
}
