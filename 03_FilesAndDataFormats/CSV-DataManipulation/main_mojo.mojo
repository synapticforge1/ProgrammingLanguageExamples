# Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in work_mojo/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file). Mojo has no CSV library, so the fields (no commas or quotes, as the task allows) are cut with split.
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/data.csv"):
                remove("work_mojo/data.csv")
            if exists("work_mojo/data_revised.csv"):
                remove("work_mojo/data_revised.csv")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


# sum of a row of integers, or "NA" when a cell is not a number
def sum_row(row: List[String]) -> String:
    var total = 0
    for cell in row:
        try:
            total += atol(String(cell.strip()))
        except:
            return "NA"
    return String(total)


def main() raises:
    remove_work()
    mkdir("work_mojo")
    var sample: String
    with open("rsc/data.csv", "r") as f:
        sample = f.read()
    with open("work_mojo/data.csv", "w") as f:
        f.write(sample)

    var text: String
    with open("work_mojo/data.csv", "r") as f:
        text = f.read()
    var result = String()
    var first = True
    for raw in text.split("\n"):
        var line = String(raw.strip())
        if line.byte_length() == 0:
            continue
        var extra: String
        if first:
            extra = "SUM"
            first = False
        else:
            extra = sum_row([String(c) for c in line.split(",")])
        result += line + "," + extra + "\n"
    with open("work_mojo/data_revised.csv", "w") as f:
        f.write(result)

    with open("work_mojo/data_revised.csv", "r") as f:
        print(f.read(), end="")
    remove_work()
