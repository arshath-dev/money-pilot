import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import '../../data/local/app_database.dart';
import '../../data/repositories/providers.dart';

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService(ref.watch(databaseProvider));
});

class ExportService {
  final AppDatabase _db;
  ExportService(this._db);

  Future<String> exportTransactionsToCsv() async {
    final transactions = await _db.select(_db.transactions).get();
    
    List<List<dynamic>> rows = [];
    rows.add([
      'ID', 'Account ID', 'Category ID', 'Amount', 'Type', 'Title', 'Date', 'Note', 'Linked Project ID'
    ]);
    
    for (final t in transactions) {
      rows.add([
        t.id,
        t.accountId,
        t.categoryId ?? '',
        t.amount,
        t.type,
        t.title,
        t.date.toIso8601String(),
        t.note ?? '',
        t.linkedProjectId ?? '',
      ]);
    }
    
    String csv = Csv().encode(rows);
    
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/moneypilot_transactions_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csv);
    
    // Log backup event
    await _db.into(_db.backupLogsTable).insert(
      BackupLogsTableCompanion.insert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'csv_export',
        status: 'success',
        filePath: Value(path),
        note: Value('Exported ${transactions.length} transactions'),
      ),
    );
    
    return path;
  }
}
