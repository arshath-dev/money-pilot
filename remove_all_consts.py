import re
import os

def main():
    log_path = r"C:\Users\arshath\.gemini\antigravity\brain\5787e55e-0248-45c0-9ddd-8bb6f5ec2735\.system_generated\tasks\task-1021.log"
    with open(log_path, 'r', encoding='utf-8') as f:
        log_content = f.read()

    # Find all unique files with invalid_constant
    files_to_strip = set()
    lines = log_content.splitlines()
    for line in lines:
        if 'invalid_constant' in line or 'non_constant_list_element' in line:
            match = re.search(r'- (lib\\[^:]+):\d+:\d+ -', line)
            if match:
                file_path = os.path.join(r"d:\development\finance_manager", match.group(1))
                files_to_strip.add(file_path)
                
    for file_path in files_to_strip:
        if os.path.exists(file_path):
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            # Replace all occurrences of 'const ' with ''
            # Careful not to replace 'const' inside words, so use word boundary
            content = re.sub(r'\bconst\s+', '', content)
            
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)

    print(f"Stripped all consts from {len(files_to_strip)} files.")

if __name__ == '__main__':
    main()
