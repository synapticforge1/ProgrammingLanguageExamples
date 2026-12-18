# Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in work_mojo/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/output.txt"):
                remove("work_mojo/output.txt")
            if exists("work_mojo/docs"):
                rmdir("work_mojo/docs")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def main() raises:
    remove_work()
    if not exists("work_mojo"):
        mkdir("work_mojo")

    var dir_paths: List[String] = ["docs"]
    var file_paths: List[String] = ["output.txt"]

    for path in dir_paths:
        var full = "work_mojo/" + path
        if exists(full):
            print(path, "already exists")
        else:
            mkdir(full)
            print(path, "successfully created")

    for path in file_paths:
        var full = "work_mojo/" + path
        if exists(full):
            print(path, "already exists")
        else:
            with open(full, "w") as f:
                f.write("")
            print(path, "successfully created")

    print("Filesystem root skipped (D82): creating files there needs administrator rights")
    remove_work()
