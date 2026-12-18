# Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in a fresh work_mojo/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


# Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/input.txt"):
                remove("work_mojo/input.txt")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def remove_lines(name: String, file_name: String, start_line: Int, num_lines: Int) raises:
    if not exists(file_name):
        print(name, "does not exist")
        return
    var text: String
    with open(file_name, "r") as f:
        text = f.read()
    var lines = text.split("\n")
    # a final newline leaves an empty last piece: it is not a line
    var ends_with_newline = text.endswith("\n")
    var size = len(lines)
    if ends_with_newline:
        size -= 1
    if start_line > size:
        print("The starting line is beyond the length of the file")
        return
    var n = num_lines
    if start_line + num_lines - 1 > size:
        print("Attempting to remove some lines which are beyond the end of the file")
        n = size - start_line + 1
    var kept: List[String] = []
    for i in range(size):
        if i < start_line - 1 or i >= start_line - 1 + n:
            kept.append(String(lines[i]))
    var out = "\n".join(kept)
    if ends_with_newline:
        out += "\n"
    with open(file_name, "w") as f:
        f.write(out)


def print_file(name: String, file_name: String, message: String) raises:
    if not exists(file_name):
        print(name, "does not exist")
        return
    print("\nContents of " + name + " " + message + ":")
    var text: String
    with open(file_name, "r") as f:
        text = f.read()
    var lines = text.split("\n")
    var size = len(lines)
    if text.endswith("\n"):
        size -= 1
    for i in range(size):
        print(String(lines[i].strip()))


def main() raises:
    remove_work()
    mkdir("work_mojo")
    var data: String
    with open("rsc/input_original.txt", "r") as f:
        data = f.read()
    with open("work_mojo/input.txt", "w") as f:
        f.write(data)

    print_file("input.txt", "work_mojo/input.txt", "before removal")
    remove_lines("input.txt", "work_mojo/input.txt", 2, 3)
    print_file("input.txt", "work_mojo/input.txt", "after removal of 3 lines starting from the second")
    remove_work()
