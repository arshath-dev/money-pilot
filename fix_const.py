import re
import os

def main():
    log_path = r"C:\Users\arshath\.gemini\antigravity\brain\5787e55e-0248-45c0-9ddd-8bb6f5ec2735\.system_generated\tasks\task-912.log"
    with open(log_path, 'r', encoding='utf-8') as f:
        log_content = f.read()

    lines = log_content.splitlines()
    for line in lines:
        if 'invalid_constant' in line or 'non_constant_list_element' in line:
            # Parse file, line, col
            # Example: error - Invalid constant value - lib\features\settings\screens\pin_screen.dart:59:93 - invalid_constant
            match = re.search(r'- (lib\\[^:]+):(\d+):(\d+) -', line)
            if match:
                file_path = os.path.join(r"d:\development\finance_manager", match.group(1))
                line_num = int(match.group(2)) - 1 # 0-indexed
                col_num = int(match.group(3)) - 1
                
                if os.path.exists(file_path):
                    with open(file_path, 'r', encoding='utf-8') as f2:
                        file_lines = f2.readlines()
                        
                    if line_num < len(file_lines):
                        target_line = file_lines[line_num]
                        # find the nearest 'const' before the column or just replace 'const ' with '' on that line
                        if 'const ' in target_line:
                            file_lines[line_num] = target_line.replace('const ', '')
                            with open(file_path, 'w', encoding='utf-8') as f3:
                                f3.writelines(file_lines)

    print("Fixed invalid constants.")

if __name__ == '__main__':
    main()
