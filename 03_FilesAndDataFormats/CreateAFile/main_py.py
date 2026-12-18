# Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder (removed at the end), creates output.txt and docs/ as the task names them, skips the filesystem root (it needs administrator rights), and retries removal (Windows can briefly hold a deleted file).
import os
import shutil
import time


def remove_work(work):
    # Windows can briefly hold a deleted file, so removal retries
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError("cannot remove " + work)

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    work = cwd+"/work_py"
    remove_work(work)
    os.makedirs(work, exist_ok=True)
    file_paths = ["output.txt"]
    dir_paths = ["docs"]

    for path in dir_paths:
        try:
            os.mkdir(work+"/"+path)
            print(f"{path} successfully created")
        except FileExistsError:
            print(f"{path} already exists")

    for path in file_paths:
        try:
            with open(work+"/"+path, 'x') as f:
                print(f"{path} successfully created")
        except FileExistsError:
            print(f"{path} already exists")

    print("Filesystem root skipped (D82): creating files there needs administrator rights")
    remove_work(work)
