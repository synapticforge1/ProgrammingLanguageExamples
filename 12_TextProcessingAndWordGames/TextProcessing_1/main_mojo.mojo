# Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format specs ({:7.3f}), so fixed(x, width, left) builds fixed 3-decimal text by hand,
# rounding the exact binary value half-to-even like Python does.


def fixed(x: Float64, width: Int, left: Bool = False) -> String:
    var neg = x < 0
    var v = -x if neg else x
    # exact rounding: v*1000 would round twice (inexact), so scale the exact fraction instead
    var ip = Int(v)
    # fraction * 2^56 is an exact integer for v >= 1/8; 1000 = 8 * 125 keeps t below 2^63
    var m = Int((v - Float64(ip)) * 72057594037927936.0)
    var t = m * 125
    var q = t >> 53
    var rem = t & 9007199254740991
    var half = 4503599627370496
    if rem > half or (rem == half and (q & 1) == 1):
        q += 1
    var n = ip * 1000 + q
    var frac = String(n % 1000)
    while frac.byte_length() < 3:
        frac = "0" + frac
    var s = String(n // 1000) + "." + frac
    if neg:
        s = "-" + s
    while s.byte_length() < width:
        s = s + " " if left else " " + s
    return s


def pad(n: Int, width: Int) -> String:
    var s = String(n)
    while s.byte_length() < width:
        s = " " + s
    return s


def main() raises:
    var path = "rsc/readings.txt"
    var text: String
    with open(path, "r") as f:
        text = f.read()
    var grand_total = 0.0
    var readings = 0
    var date = String("")
    var run = 0
    var max_run = -1
    var finish_line = String("")

    for raw in text.split("\n"):
        var fields = String(raw).split()
        if len(fields) == 0:
            continue
        date = String(fields[0])
        if len(fields) == 49:
            var accept = 0
            var total = 0.0
            for i in range(1, len(fields), 2):
                if Int(fields[i + 1]) >= 1:
                    accept += 1
                    total += Float64(fields[i])
                    if run > max_run:
                        max_run = run
                        finish_line = date
                    run = 0
                else:
                    run += 1
            grand_total += total
            readings += accept
            if accept > 0:
                print(
                    "Line:  " + date + "  Reject: " + pad(24 - accept, 2)
                    + "  Accept: " + pad(accept, 2)
                    + "  Line_tot: " + fixed(total, 7)
                    + "  Line_avg: " + fixed(total / Float64(accept), 7)
                )
            else:
                print("Line:  " + date + "  Reject: 24  Accept:  0  Line_tot:   0.000  Line_avg:   0.000")
        else:
            print("Line:  " + date + " does not have 49 fields and has been ignored")

    if run > max_run:
        max_run = run
        finish_line = date

    var average = grand_total / Float64(readings) if readings > 0 else 0.0
    print("\nFile     = readings.txt")
    print("Total    = " + fixed(grand_total, 7))
    print("Readings = " + String(readings))
    print("Average  = " + fixed(average, 7, True))
    print("\nMaximum run of " + String(max_run) + " consecutive false readings")
    print("ends at line starting with date: " + finish_line)
