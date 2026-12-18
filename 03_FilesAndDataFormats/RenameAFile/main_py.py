# Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ copy of docs/ (removed at the end) so the folder stays unchanged, prints relative names, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import os
import shutil
import time

# Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
def remove_work(work):
    for attempt in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError(f"cannot remove {work}")

def main():
    # Get the directory where the script is located
    cwd = os.path.dirname(os.path.abspath(__file__))
    work = os.path.join(cwd, "work_py")
    remove_work(work)
    os.makedirs(os.path.join(work, "docs"), exist_ok=True)
    shutil.copy(os.path.join(cwd, "docs", "input.txt"), os.path.join(work, "docs", "input.txt"))

    # Use os.path.join for safer path construction
    # Mapping: (old_name, new_name)
    rename_map = {
        "docs/input.txt": "docs/output.txt",
        "docs": "mydocs"
    }

    for old_name, new_name in rename_map.items():
        old_path = os.path.join(work, old_name)
        new_path = os.path.join(work, new_name)

        if not os.path.exists(old_path):
            print(f"Error: The source '{old_name}' was not found")
            continue

        try:
            for attempt in range(100):
                try:
                    os.rename(old_path, new_path)
                    break
                except PermissionError:
                    if attempt == 99:
                        raise
                    time.sleep(0.02)
            print(f"Renamed {old_name} to {new_name}")
        except PermissionError:
            print(f"Error: Permission denied. Is '{old_name}' open in another program?")
        except OSError as e:
            print(f"Error: Could not rename '{old_name}'. {e}")

    print(f"mydocs/output.txt exists: {str(os.path.exists(os.path.join(work, 'mydocs', 'output.txt'))).lower()}")
    remove_work(work)
    print("Filesystem root: skipped (needs administrator rights)")

if __name__ == "__main__":
    main()
