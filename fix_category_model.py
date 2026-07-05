import os

path = r"lib\data\models\category_model.dart"
with open(path, 'r') as f:
    content = f.read()

content = content.replace("DateTime? deletedAt;", "DateTime? updatedAt;\n  final DateTime? deletedAt;")
content = content.replace("this.deletedAt,", "this.updatedAt,\n    this.deletedAt,")
content = content.replace("DateTime? deletedAt,", "DateTime? updatedAt,\n    DateTime? deletedAt,")
content = content.replace("deletedAt: deletedAt ?? this.deletedAt,", "updatedAt: updatedAt ?? this.updatedAt,\n      deletedAt: deletedAt ?? this.deletedAt,")

with open(path, 'w') as f:
    f.write(content)

print('CategoryModel updated.')
