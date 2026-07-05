import os

repos = {
    'bill': 'Bill',
    'wishlist': 'Wishlist',
    'subscription': 'Subscription',
    'pending_payment': 'PendingPayment',
    'investment': 'Investment'
}

for prefix, name in repos.items():
    interface = f'''import '../models/{prefix}_model.dart';

abstract class {name}Repository {{
  Future<List<{name}Model>> get{name}s();
  Future<{name}Model?> get{name}ById(String id);
  Future<void> insert{name}({name}Model item);
  Future<void> update{name}({name}Model item);
  Future<void> delete{name}(String id);
}}
'''
    
    drift_impl = f'''import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/{prefix}_model.dart';
import '{prefix}_repository.dart';

class Drift{name}Repository implements {name}Repository {{
  final AppDatabase _db;

  Drift{name}Repository(this._db);

  @override
  Future<List<{name}Model>> get{name}s() async {{
    return [];
  }}

  @override
  Future<{name}Model?> get{name}ById(String id) async {{
    return null;
  }}

  @override
  Future<void> insert{name}({name}Model item) async {{
  }}

  @override
  Future<void> update{name}({name}Model item) async {{
  }}

  @override
  Future<void> delete{name}(String id) async {{
  }}
}}
'''
    with open(os.path.join('lib', 'data', 'repositories', f'{prefix}_repository.dart'), 'w') as f:
        f.write(interface)
    
    with open(os.path.join('lib', 'data', 'repositories', f'drift_{prefix}_repository.dart'), 'w') as f:
        f.write(drift_impl)

print('Dummy repos generated.')
