# Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D82): works in a fresh work_mojo/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


# Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/filename.txt"):
                remove("work_mojo/filename.txt")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def write_entire_file(path: String, text: String) raises -> Int:
    with open(path, "w") as f:
        f.write(text)
    with open(path, "r") as f:
        return len(f.read_bytes())


def main() raises:
    remove_work()
    mkdir("work_mojo")
    var path = String("work_mojo/filename.txt")

    var n = write_entire_file(path, "Old content, longer than the new text.")
    print("wrote filename.txt (" + String(n) + " bytes)")

    n = write_entire_file(path, "Sample text.")
    print("overwrote filename.txt (" + String(n) + " bytes)")

    with open(path, "r") as f:
        print("read back: " + f.read())

    remove_work()
