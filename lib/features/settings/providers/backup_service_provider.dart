
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BackupService {
  Future<String> exportToJson() async { return '{}'; }
  Future<String> exportToCsv() async { return ''; }
  Future<bool> importFromJson(String json) async { return true; }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService();
});
