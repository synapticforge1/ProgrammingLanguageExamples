# Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import shutil
import sys
import time
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
def remove_work():
    # retry while the folder still exists (Windows can briefly hold a deleted file)
    for _ in range(50):
        shutil.rmtree("work_py", ignore_errors=True)
        if not Path("work_py").exists():
            return
        time.sleep(0.02)
    raise OSError("cannot remove work_py")


remove_work()
Path("work_py").mkdir(exist_ok=True)
filename = "work_py/filename.txt"

any_string = "Old content, longer than the new text."
Path(filename).write_text(any_string)
print(f"wrote filename.txt ({len(Path(filename).read_bytes())} bytes)")

any_binary_data = b"Sample text."
Path(filename).write_bytes(any_binary_data)
print(f"overwrote filename.txt ({len(Path(filename).read_bytes())} bytes)")

with open(filename) as f:
    print("read back: " + f.read())
remove_work()
