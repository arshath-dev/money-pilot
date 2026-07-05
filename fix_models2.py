import os
import glob

models_dir = r"lib\data\models"

def add_updated_at(content):
    content = content.replace("DateTime? deletedAt;", "DateTime updatedAt;\n  final DateTime? deletedAt;")
    content = content.replace("this.deletedAt,", "required this.updatedAt,\n    this.deletedAt,")
    content = content.replace("DateTime? deletedAt,", "DateTime? updatedAt,\n    DateTime? deletedAt,")
    content = content.replace("deletedAt: deletedAt ?? this.deletedAt,", "updatedAt: updatedAt ?? this.updatedAt,\n      deletedAt: deletedAt ?? this.deletedAt,")
    return content

for file in glob.glob(os.path.join(models_dir, '*_model.dart')):
    with open(file, 'r') as f:
        content = f.read()
    
    if "updatedAt" not in content:
        content = add_updated_at(content)
        with open(file, 'w') as f:
            f.write(content)

print('Models updated with updatedAt.')
