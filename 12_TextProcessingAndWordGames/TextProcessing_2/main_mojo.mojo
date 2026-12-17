# Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no fixed-decimal float formatter, so percent() builds the two decimals from integers.

def percent(part: Int, total: Int) -> String:
    # round half up of part/total*100 to 2 decimals, using integer math
    var hundredths = (part * 20000 + total) // (2 * total)
    var frac = hundredths % 100
    var s = String(hundredths // 100) + "."
    if frac < 10:
        s += "0"
    return s + String(frac)

def main() raises:
    var count = 0
    var invalid = 0
    var all_good = 0
    var dates: List[String] = []
    var seen: Dict[String, Int] = {}

    var text = open("rsc/readings.txt", "r").read()
    for line in text.split("\n"):
        if line.byte_length() == 0:
            continue
        count += 1
        var fields = line.split()
        if len(fields) == 49:
            var date = String(fields[0])
            if date in seen:
                seen[date] = seen[date] + 1
            else:
                seen[date] = 1
                dates.append(date)
            var good = 0
            for i in range(2, len(fields), 2):
                if Int(fields[i]) >= 1:
                    good += 1
            if good == 24:
                all_good += 1
        else:
            invalid += 1

    print("File = rsc/readings.txt")
    print("\nDuplicated dates:")
    for d in dates:
        var v = seen[d]
        if v > 1:
            print("  " + d + " (" + String(v) + " times)")

    print("\nTotal number of records   : " + String(count))
    print("Number of invalid records : " + String(invalid) + " (" + percent(invalid, count) + "%)")
    print("Number which are all good : " + String(all_good) + " (" + percent(all_good, count) + "%)")
