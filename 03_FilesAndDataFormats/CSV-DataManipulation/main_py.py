import csv
import sys
import os

cwd = os.path.dirname(os.path.abspath(__file__))

def read_sample():
    try:
        with open(cwd + "/rsc/data.csv", "r") as f:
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
        with open(cwd + "/rsc/data_revised_py.csv", "w", newline='') as f:
            writer = csv.writer(f)
            writer.writerows(rows)
    except IOError as e:
        print(f"Error writing file: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    rows = read_sample()
    append_sum(rows)
    write_changes(rows)

