import shutil
import os

def reset_files():
    cwd = os.path.dirname(os.path.abspath(__file__))
    source = cwd + "/rsc/input_original.txt"
    # List of target files used by your scripts
    targets = [cwd + "/rsc/input_py.txt", cwd + "/rsc/input_rs.txt", cwd + "/rsc/input_ts.txt"]

    if not os.path.exists(source):
        print(f"Error: Source file '{source}' not found.")
        return

    print(f"Resetting files from '{source}'...")
    
    for target in targets:
        try:
            # shutil.copy2 preserves metadata while copying the content
            shutil.copy2(source, target)
            print(f"  [SUCCESS] {target} has been reset.")
        except Exception as e:
            print(f"  [ERROR] Could not reset {target}: {e}")

if __name__ == "__main__":
    reset_files()