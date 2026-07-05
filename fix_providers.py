with open('lib/data/repositories/providers.dart', 'r') as f:
    lines = f.readlines()

imports = [line for line in lines if line.startswith('import ')]
others = [line for line in lines if not line.startswith('import ')]

with open('lib/data/repositories/providers.dart', 'w') as f:
    f.writelines(imports)
    f.write('\n')
    f.writelines(others)

print('Fixed imports order.')
