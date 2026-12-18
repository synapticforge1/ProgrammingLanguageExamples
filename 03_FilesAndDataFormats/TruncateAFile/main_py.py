# Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works on a copy in work_py/ (removed at the end) so rsc/test.txt stays unchanged; prints before/after lines,
# a success message, a removal that retries (Windows can briefly hold a deleted file), and "File not found" for a missing file (the system's own message differs between machines).
import os
import shutil
import time

def remove_work(work: str) -> None:  # retries removal (Windows can briefly hold a deleted file)
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        try:
            if not os.path.exists(work):
                return
        except OSError:
            pass  # cannot even look: still there
        time.sleep(0.02)
    shutil.rmtree(work)  # last try: raises if the folder still cannot go

def truncate_file(file_name: str, new_size: int) -> None:
    if not os.path.exists(file_name):
        print("File not found")
        return
    try:
        if new_size >= os.path.getsize(file_name):
            print("Requested file size isn't less than existing size")
        else:
            with open(file_name, "r+b") as file:
                file.truncate(new_size)
            print(f"Truncated {os.path.basename(file_name)} to {new_size} bytes")
    except Exception as ex:
        print(str(ex))

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    work = cwd + "/work_py"
    remove_work(work)
    os.makedirs(work, exist_ok=True)
    file_path = work + "/test.txt"
    shutil.copyfile(cwd + "/rsc/test.txt", file_path)
    print(f"before: test.txt has {os.path.getsize(file_path)} bytes")
    truncate_file(file_path, 10)
    with open(file_path, "rb") as f:
        text = f.read().decode("utf-8")
    print(f"after: test.txt has {os.path.getsize(file_path)} bytes: {text}")
    truncate_file(file_path, 10)
    truncate_file(work + "/missing.txt", 5)
    remove_work(work)
