import os
import sys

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
    
    print(f"\nContents of {file_name} {message}:")
    with open(file_name, 'r') as f:
        for line in f:
            print(line.strip())

def main():
    # Check if a filename was provided as a command-line argument
    # sys.argv[0] is the script name; sys.argv[1] would be the first argument
    if len(sys.argv) > 1:
        file_path = sys.argv[1]
    else:
        cwd = os.path.dirname(os.path.abspath(__file__))
        file_path = cwd + "/rsc/input_py.txt"
    
    print_file(file_path, "before removal")
    remove_lines(file_path, 2, 3)
    print_file(file_path, "after removal of 3 lines starting from the second")

if __name__ == "__main__":
    main()