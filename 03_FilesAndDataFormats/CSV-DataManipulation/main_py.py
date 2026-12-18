# Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder on a copy of rsc/data.csv (removed at the end), prints the revised file, and retries removal (Windows can briefly hold a deleted file).
import csv
import shutil
import sys
import os
import time

cwd = os.path.dirname(os.path.abspath(__file__))
work = cwd + "/work_py"

def remove_work():
    # Windows can briefly hold a deleted file, so removal retries
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError("cannot remove work_py")

def read_sample():
    try:
        with open(work + "/data.csv", "r") as f:
            reader = csv.reader(f)
            rows = list(reader)
        return rows
    except IOError as e:
        print(f"Error reading file: {e}", file=sys.stderr)
        sys.exit(1)

def append_sum(rows):
    rows[0].append("SUM")
    for i in range(1, len(rows)):
        rows[i].append(sum_row(rows[i]))

def sum_row(row):
    try:
        return str(sum(int(x) for x in row))
    except ValueError:
        return "NA"

def write_changes(rows):
    try:
        with open(work + "/data_revised_py.csv", "w", newline='') as f:
            writer = csv.writer(f)
            writer.writerows(rows)
    except IOError as e:
        print(f"Error writing file: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    remove_work()
    os.makedirs(work)
    shutil.copy(cwd + "/rsc/data.csv", work + "/data.csv")
    rows = read_sample()
    append_sum(rows)
    write_changes(rows)
    with open(work + "/data_revised_py.csv", "r") as f:
        sys.stdout.write(f.read())
    remove_work()
