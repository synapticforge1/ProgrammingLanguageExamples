# Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D82): works in a fresh work_mojo/ copy of docs/ (removed at the end) so the folder stays unchanged, calls libc rename (Mojo 1.2 has no os.rename), and skips the filesystem root (needs administrator rights). Removal of the work folder is retried too (Windows can briefly hold a deleted file).
from std.ffi import external_call
from std.time import sleep
from std.os import makedirs, remove, rmdir, listdir
from std.os.path import exists, isdir


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


# Mojo 1.2 has no os.rename: call libc rename.
def rename(old: String, new: String) raises:
    var a = cstr(old)
    var b = cstr(new)
    if external_call["rename", Int32](a.unsafe_ptr(), b.unsafe_ptr()) != 0:
        raise Error("rename failed: " + old)


def remove_all(path: String) raises:
    if not exists(path):
        return
    if isdir(path):
        for name in listdir(path):
            remove_all(path + "/" + name)
        rmdir(path)
    else:
        remove(path)


# Remove the work folder, retrying while it is still there (the folder is on the Windows drive, which can briefly hold a deleted file).
def remove_work() raises:
    for _ in range(50):
        try:
            remove_all("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def main() raises:
    remove_work()
    makedirs("work_mojo/docs")
    var text: String
    with open("docs/input.txt", "r") as f:
        text = f.read()
    with open("work_mojo/docs/input.txt", "w") as f:
        f.write(text)

    rename("work_mojo/docs/input.txt", "work_mojo/docs/output.txt")
    print("Renamed docs/input.txt to docs/output.txt")
    rename("work_mojo/docs", "work_mojo/mydocs")
    print("Renamed docs to mydocs")
    print("mydocs/output.txt exists:", "true" if exists("work_mojo/mydocs/output.txt") else "false")
    remove_work()
    print("Filesystem root: skipped (needs administrator rights)")
