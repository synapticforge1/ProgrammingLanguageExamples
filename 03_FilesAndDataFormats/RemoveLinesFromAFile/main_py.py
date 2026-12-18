# Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works on a copy of rsc/input_original.txt in a fresh work_py/ folder (removed at the end) and prints the name input.txt, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import os
import shutil
import sys
import time

def remove_work(work: str):
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError(f"cannot remove {work}")

def remove_lines(file_name: str, start_line: int = 1, num_lines: int = 1):
    assert file_name and start_line >= 1 and num_lines >= 1, "Invalid input parameters"
    
    if not os.path.exists(file_name):
        print(f"{file_name} does not exist")
        return
    
    with open(file_name, 'r') as f:
        lines = f.readlines()
    
    size = len(lines)
    if start_line > size:
        print("The starting line is beyond the length of the file")
        return
    
    n = num_lines
    if start_line + num_lines - 1 > size:
        print("Attempting to remove some lines which are beyond the end of the file")
        n = size - start_line + 1
    
    new_lines = lines[:start_line-1] + lines[start_line+n-1:]
    text = ''.join(new_lines)
    
    with open(file_name, 'w') as f:
        f.write(text)

def print_file(file_name: str, message: str = ""):
    assert file_name, "File name cannot be empty"
    
    if not os.path.exists(file_name):
        print(f"{file_name} does not exist")
        return
    
    print(f"\nContents of {os.path.basename(file_name)} {message}:")
    with open(file_name, 'r') as f:
        for line in f:
            print(line.strip())

def main():
    # Check if a filename was provided as a command-line argument
    # sys.argv[0] is the script name; sys.argv[1] would be the first argument
    work = None
    if len(sys.argv) > 1:
        file_path = sys.argv[1]
    else:
        cwd = os.path.dirname(os.path.abspath(__file__))
        work = cwd + "/work_py"
        remove_work(work)
        os.makedirs(work, exist_ok=True)
        file_path = work + "/input.txt"
        shutil.copyfile(cwd + "/rsc/input_original.txt", file_path)
    
    print_file(file_path, "before removal")
    remove_lines(file_path, 2, 3)
    print_file(file_path, "after removal of 3 lines starting from the second")
    if work:
        remove_work(work)

if __name__ == "__main__":
    main()
