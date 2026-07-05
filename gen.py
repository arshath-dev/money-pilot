import os

models_data = [
    {
        'name': 'Bill',
        'table_name': 'Bills',
        'file': 'bill_model.dart',
        'repo_file': 'bill_repository.dart',
        'drift_repo_file': 'drift_bill_repository.dart',
        'fields': [
            ('String', 'id', True),
            ('String', 'name', True),
            ('double', 'amount', True),
            ('DateTime', 'dueDate', True),
            ('String', 'frequency', True),
            ('String', 'status', True),
            ('bool', 'reminderEnabled', True),
            ('String', 'accountId', True),
            ('DateTime', 'createdAt', True),
            ('DateTime', 'updatedAt', True),
            ('String?', 'remoteId', False),
            ('String', 'syncStatus', True),
            ('DateTime?', 'lastSyncedAt', False),
            ('DateTime?', 'deletedAt', False),
            ('String?', 'deviceId', False),
        ]
    },
    {
        'name': 'Subscription',
        'table_name': 'Subscriptions',
        'file': 'subscription_model.dart',
        'repo_file': 'subscription_repository.dart',
        'drift_repo_file': 'drift_subscription_repository.dart',
        'fields': [
            ('String', 'id', True),
            ('String', 'name', True),
            ('double', 'amount', True),
            ('String', 'billingCycle', True),
            ('DateTime', 'nextRenewalDate', True),
            ('String', 'status', True),
            ('String?', 'note', False),
            ('String', 'accountId', True),
            ('DateTime', 'createdAt', True),
            ('DateTime', 'updatedAt', True),
            ('String?', 'remoteId', False),
            ('String', 'syncStatus', True),
            ('DateTime?', 'lastSyncedAt', False),
            ('DateTime?', 'deletedAt', False),
            ('String?', 'deviceId', False),
        ]
    },
    {
        'name': 'Wishlist',
        'table_name': 'Wishlist',
        'file': 'wishlist_model.dart',
        'repo_file': 'wishlist_repository.dart',
        'drift_repo_file': 'drift_wishlist_repository.dart',
        'fields': [
            ('String', 'id', True),
            ('String', 'itemName', True),
            ('double', 'estimatedCost', True),
            ('String', 'priority', True),
            ('DateTime?', 'targetDate', False),
            ('double', 'savedAmount', True),
            ('String', 'status', True),
            ('DateTime', 'createdAt', True),
            ('DateTime', 'updatedAt', True),
            ('String?', 'remoteId', False),
            ('String', 'syncStatus', True),
            ('DateTime?', 'lastSyncedAt', False),
            ('DateTime?', 'deletedAt', False),
            ('String?', 'deviceId', False),
        ]
    },
    {
        'name': 'Investment',
        'table_name': 'Investments',
        'file': 'investment_model.dart',
        'repo_file': 'investment_repository.dart',
        'drift_repo_file': 'drift_investment_repository.dart',
        'fields': [
            ('String', 'id', True),
            ('String', 'name', True),
            ('String', 'type', True),
            ('double', 'amountInvested', True),
            ('double', 'currentValue', True),
            ('String', 'status', True),
            ('DateTime', 'createdAt', True),
            ('DateTime', 'updatedAt', True),
            ('String?', 'remoteId', False),
            ('String', 'syncStatus', True),
            ('DateTime?', 'lastSyncedAt', False),
            ('DateTime?', 'deletedAt', False),
            ('String?', 'deviceId', False),
        ]
    },
    {
        'name': 'InvestmentValueHistory',
        'table_name': 'InvestmentValueHistory',
        'file': 'investment_value_history_model.dart',
        'repo_file': 'investment_value_history_repository.dart',
        'drift_repo_file': 'drift_investment_value_history_repository.dart',
        'fields': [
            ('String', 'id', True),
            ('String', 'investmentId', True),
            ('double', 'value', True),
            ('DateTime', 'date', True),
            ('String?', 'note', False),
            ('DateTime', 'createdAt', True),
            ('DateTime', 'updatedAt', True),
            ('String?', 'remoteId', False),
            ('String', 'syncStatus', True),
            ('DateTime?', 'lastSyncedAt', False),
            ('DateTime?', 'deletedAt', False),
            ('String?', 'deviceId', False),
        ]
    }
]

def get_parse_code(type, name):
    if type == 'DateTime':
        return f"DateTime.parse(map['{name}'] as String)"
    elif type == 'DateTime?':
        return f"map['{name}'] != null ? DateTime.parse(map['{name}'] as String) : null"
    elif type == 'double':
        return f"(map['{name}'] as num).toDouble()"
    elif type == 'double?':
        return f"map['{name}'] != null ? (map['{name}'] as num).toDouble() : null"
    else:
        return f"map['{name}'] as {type}"

def get_map_code(type, name):
    if type == 'DateTime':
        return f"{name}.toIso8601String()"
    elif type == 'DateTime?':
        return f"{name}?.toIso8601String()"
    else:
        return f"{name}"

# Ensure directories exist
os.makedirs('lib/data/models', exist_ok=True)
os.makedirs('lib/data/repositories', exist_ok=True)

for m in models_data:
    model_name = m['name'] + 'Model'
    # Generate Model
    fields_def = '\n'.join([f"  final {f[0]} {f[1]};" for f in m['fields']])
    constructor_args = '\n'.join([f"    {'required ' if f[2] else ''}this.{f[1]}," for f in m['fields']])
    copy_with_args = '\n'.join([f"    {f[0].replace('?', '')}? {f[1]}," for f in m['fields']])
    copy_with_body = '\n'.join([f"      {f[1]}: {f[1]} ?? this.{f[1]}," for f in m['fields']])
    to_map_body = '\n'.join([f"      '{f[1]}': {get_map_code(f[0], f[1])}," for f in m['fields']])
    from_map_body = '\n'.join([f"      {f[1]}: {get_parse_code(f[0], f[1])}," for f in m['fields']])
    eq_body = '\n'.join([f"      other.{f[1]} == {f[1]} &&" for f in m['fields']])[:-3]
    hash_body = '\n'.join([f"      {f[1]}.hashCode ^" for f in m['fields']])[:-2]
    
    model_code = f"""class {model_name} {{
{fields_def}

  const {model_name}({{
{constructor_args}
  }});

  {model_name} copyWith({{
{copy_with_args}
  }}) {{
    return {model_name}(
{copy_with_body}
    );
  }}

  Map<String, dynamic> toMap() {{
    return {{
{to_map_body}
    }};
  }}

  factory {model_name}.fromMap(Map<String, dynamic> map) {{
    return {model_name}(
{from_map_body}
    );
  }}

  @override
  bool operator ==(Object other) {{
    if (identical(this, other)) return true;
  
    return other is {model_name} &&
{eq_body};
  }}

  @override
  int get hashCode {{
    return {hash_body};
  }}
}}
"""
    
    with open(f"lib/data/models/{m['file']}", 'w') as f:
        f.write(model_code)

    # Generate Interface
    repo_code = f"""import '../models/{m['file']}';

abstract class {m['name']}Repository {{
  Stream<List<{model_name}>> get{m['table_name']}();
  Future<{model_name}?> get{m['name']}ById(String id);
  Future<void> insert{m['name']}({model_name} item);
  Future<void> update{m['name']}({model_name} item);
  Future<void> delete{m['name']}(String id);
}}
"""
    with open(f"lib/data/repositories/{m['repo_file']}", 'w') as f:
        f.write(repo_code)
        
    # Generate Drift Implementation
    drift_repo_code = f"""import 'package:drift/drift.dart';
import '../local/database.dart';
import '../models/{m['file']}';
import '{m['repo_file']}';

class Drift{m['name']}Repository implements {m['name']}Repository {{
  final AppDatabase _db;

  Drift{m['name']}Repository(this._db);

  {model_name} _mapToModel({m['name']}Data data) {{
    return {model_name}(
{chr(10).join([f"      {f[1]}: data.{f[1]}," for f in m['fields']])}
    );
  }}

  {m['table_name']}Companion _mapToCompanion({model_name} model) {{
    return {m['table_name']}Companion(
{chr(10).join([f"      {f[1]}: Value(model.{f[1]})," for f in m['fields']])}
    );
  }}

  @override
  Stream<List<{model_name}>> get{m['table_name']}() {{
    return _db.select(_db.{m['table_name'][0].lower() + m['table_name'][1:]}).watch().map((rows) {{
      return rows.map((row) => _mapToModel(row)).toList();
    }});
  }}

  @override
  Future<{model_name}?> get{m['name']}ById(String id) async {{
    final query = _db.select(_db.{m['table_name'][0].lower() + m['table_name'][1:]})..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? _mapToModel(result) : null;
  }}

  @override
  Future<void> insert{m['name']}({model_name} item) async {{
    await _db.into(_db.{m['table_name'][0].lower() + m['table_name'][1:]}).insert(_mapToCompanion(item));
  }}

  @override
  Future<void> update{m['name']}({model_name} item) async {{
    await _db.update(_db.{m['table_name'][0].lower() + m['table_name'][1:]}).replace(_mapToCompanion(item));
  }}

  @override
  Future<void> delete{m['name']}(String id) async {{
    await (_db.delete(_db.{m['table_name'][0].lower() + m['table_name'][1:]})..where((t) => t.id.equals(id))).go();
  }}
}}
"""
    with open(f"lib/data/repositories/{m['drift_repo_file']}", 'w') as f:
        f.write(drift_repo_code)
