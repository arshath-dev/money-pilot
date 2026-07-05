import re

db_path = 'lib/data/local/app_database.dart'
g_path = 'lib/data/local/app_database.g.dart'

c = open(db_path, encoding='utf-8').read()
tables_match = re.search(r'@DriftDatabase\(tables:\s*\[(.*?)\]\)', c, re.DOTALL)
if not tables_match:
    print("Could not find tables!")
    exit(1)

tables_str = tables_match.group(1)
tables = [t.strip() for t in tables_str.split(',') if t.strip() and not t.strip().startswith('//')]

g_content = open(g_path, encoding='utf-8').read()

export_map = []
import_inserts = []
delete_inserts = []

for t in tables:
    getter = t[0].lower() + t[1:]
    
    # We need to find the DataClass for the table.
    # Drift generated classes usually look like:
    # class [DataClass] extends DataClass implements Insertable<[DataClass]> {
    # Let's search for table mapping in g_content, like:
    # class $AccountsTable extends Accounts with TableInfo<$AccountsTable, AccountData> {
    
    m = re.search(rf'class \${t}Table extends {t} with TableInfo<\${t}Table, (.*?)> {{', g_content)
    if not m:
        m = re.search(rf'class {t} extends Table with TableInfo<{t}, (.*?)>', g_content)
    
    if not m:
        print(f"Could not find DataClass for {t}")
        # Default fallback
        data_class = t[:-1] if t.endswith('s') else t
    else:
        data_class = m.group(1).strip()
        
    export_map.append(f"      '{t}': (await db.select(db.{getter}).get()).map((e) => e.toJson()).toList(),")
    
    import_inserts.append(f"      if (json['{t}'] != null) {{")
    import_inserts.append(f"        for (var item in json['{t}']) {{")
    import_inserts.append(f"          await db.into(db.{getter}).insert({data_class}.fromJson(item), mode: InsertMode.insertOrReplace);")
    import_inserts.append(f"        }}")
    import_inserts.append(f"      }}")
    
    delete_inserts.append(f"      await db.delete(db.{getter}).go();")

dart_code = f'''import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../data/local/app_database.dart';

final dataManagementProvider = Provider((ref) => DataManagementService());

class DataManagementService {{
  Future<AppDatabase> get _db async => AppDatabase();

  Future<String> exportToJson() async {{
    final db = await _db;
    
    final Map<String, dynamic> exportData = {{
{chr(10).join(export_map)}
    }};

    final jsonStr = jsonEncode(exportData);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${{directory.path}}/moneypilot_backup.json');
    await file.writeAsString(jsonStr);
    
    return file.path;
  }}

  Future<void> importFromJson(String filePath) async {{
    final db = await _db;
    final file = File(filePath);
    if (!await file.exists()) throw Exception('Backup file not found');

    final jsonStr = await file.readAsString();
    final Map<String, dynamic> json = jsonDecode(jsonStr);

    await db.transaction(() async {{
{chr(10).join(import_inserts)}
    }});
  }}

  Future<void> clearAllData() async {{
    final db = await _db;
    await db.transaction(() async {{
{chr(10).join(delete_inserts)}
    }});
  }}
}}
'''

open('lib/features/settings/services/data_management_service.dart', 'w', encoding='utf-8').write(dart_code)
print("Generated data_management_service.dart")
