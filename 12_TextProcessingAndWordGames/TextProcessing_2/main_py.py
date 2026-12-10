# Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import re, os

def main():
    cwd = os.path.dirname(os.path.abspath(__file__))
    rx = re.compile(r'\s+')
    file_path = cwd + "/rsc/readings.txt"
    count = 0
    invalid = 0
    all_good = 0
    date_map = {}

    with open(file_path, 'r') as file:
        for line in file:
            count += 1
            fields = rx.split(line.strip())
            date = fields[0]
            if len(fields) == 49:
                date_map[date] = date_map.get(date, 0) + 1
                good = sum(1 for i in range(2, len(fields), 2) if int(fields[i]) >= 1)
                if good == 24:
                    all_good += 1
            else:
                invalid += 1

    print("File = rsc/readings.txt")
    print("\nDuplicated dates:")
    for k, v in date_map.items():
        if v > 1:
            print(f"  {k} ({v} times)")

    print(f"\nTotal number of records   : {count}")
    percent = invalid / count * 100.0
    print(f"Number of invalid records : {invalid} ({percent:.2f}%)")
    percent = all_good / count * 100.0
    print(f"Number which are all good : {all_good} ({percent:.2f}%)")

if __name__ == "__main__":
    main()

