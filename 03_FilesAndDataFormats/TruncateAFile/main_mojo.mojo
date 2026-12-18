# Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in work_mojo/. Mojo's stdlib has no truncate, so the C library's truncate() is called (external_call).
from std.ffi import external_call
from std.os import mkdir, rmdir, remove
from std.os.path import exists, isfile
from std.time import sleep


def file_size(path: String) raises -> Int:
    with open(path, "r") as f:
        return len(f.read_bytes())


def truncate_file(name: String, new_size: Int) raises:
    if not isfile(name):
        print("File not found")
        return
    if new_size >= file_size(name):
        print("Requested file size isn't less than existing size")
        return
    var rc = external_call["truncate", Int32](name.unsafe_ptr(), new_size)
    if rc != 0:
        print("truncate failed")
        return
    print("Truncated test.txt to", new_size, "bytes")


# retries removal (Windows can briefly hold a deleted file)
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/test.txt"):
                remove("work_mojo/test.txt")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    if exists("work_mojo/test.txt"):
        remove("work_mojo/test.txt")
    if exists("work_mojo"):
        rmdir("work_mojo")


def main() raises:
    remove_work()
    if not exists("work_mojo"):
        mkdir("work_mojo")
    var path = String("work_mojo/test.txt")
    var data: List[UInt8]
    with open("rsc/test.txt", "r") as src:
        data = src.read_bytes()
    with open(path, "w") as dst:
        dst.write_bytes(data)

    print("before: test.txt has", file_size(path), "bytes")
    truncate_file(path, 10)
    var text: String
    with open(path, "r") as f:
        text = f.read()
    print("after: test.txt has", file_size(path), "bytes:", text)
    truncate_file(path, 10)
    truncate_file("work_mojo/missing.txt", 5)
    remove_work()
