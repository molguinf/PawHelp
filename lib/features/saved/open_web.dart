import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

QueryExecutor openSavedDatabase() => DatabaseConnection.delayed(() async {
  final database = await WasmDatabase.open(
    databaseName: 'pawhelp',
    sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
    driftWorkerUri: Uri.base.resolve('drift_worker.dart.js'),
  );
  return database.resolvedExecutor;
}());
