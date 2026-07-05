import os
import filecmp

backup_dir = r"d:\development\finance_manager_backup\lib"
current_dir = r"d:\development\finance_manager\lib"

diffs = []
for root, dirs, files in os.walk(backup_dir):
    for f in files:
        if not f.endswith('.dart'): continue
        backup_path = os.path.join(root, f)
        rel_path = os.path.relpath(backup_path, backup_dir)
        current_path = os.path.join(current_dir, rel_path)
        
        if not os.path.exists(current_path):
            diffs.append(f"MISSING IN CURRENT: {rel_path}")
        else:
            size_backup = os.path.getsize(backup_path)
            size_current = os.path.getsize(current_path)
            if size_backup > size_current + 200: # Significant loss in size
                diffs.append(f"DOWNGRADED: {rel_path} (Backup: {size_backup}, Current: {size_current})")
            elif size_backup != size_current:
                diffs.append(f"CHANGED: {rel_path} (Backup: {size_backup}, Current: {size_current})")

with open(r"d:\development\finance_manager\scratch\diff_report.txt", "w") as f:
    f.write("\n".join(diffs))

print(f"Report generated with {len(diffs)} differences.")
