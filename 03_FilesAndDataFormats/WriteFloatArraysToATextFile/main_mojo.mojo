# Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in work_mojo/ (D82); Mojo has no format spec, so format_g builds C's %g from integer digits; removal retries (Windows can briefly hold a deleted file).
from std.math import log10, floor, sqrt
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/sqrt.dat"):
                remove("work_mojo/sqrt.dat")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def strip_zeros(s: String) -> String:
    var n = s.byte_length()
    while n > 1 and s[byte=n - 1 : n] == "0":
        n -= 1
    return String(s[byte=0:n])


# C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
def format_g(v: Float64, prec: Int) -> String:
    var exp = Int(floor(log10(v)))
    var digits = Int(round(v * 10.0 ** Float64(prec - 1 - exp)))
    if digits >= Int(10.0 ** Float64(prec)):
        digits = digits // 10
        exp += 1
    var full = String(digits)
    var s = strip_zeros(full)
    var rest = String(s[byte=1 : s.byte_length()])
    if exp < -4 or exp >= prec:
        var mant = String(s[byte=0:1])
        if rest.byte_length() > 0:
            mant += "." + rest
        var a = exp if exp >= 0 else -exp
        var out = mant + "e" + ("-" if exp < 0 else "+")
        if a < 10:
            out += "0"
        return out + String(a)
    if exp >= 0:
        var whole = String(full[byte=0 : exp + 1])
        var frac = strip_zeros(String(full[byte = exp + 1 : full.byte_length()]))
        if frac == "0":
            return whole
        return whole + "." + frac
    var zeros = String("")
    for _ in range(-exp - 1):
        zeros += "0"
    return "0." + zeros + s


def main() raises:
    remove_work()
    if not exists("work_mojo"):
        mkdir("work_mojo")

    var x: List[Float64] = [1.0, 2.0, 3.0, 1e11]
    var text = String("")
    for v in x:
        text += format_g(v, 3) + "\t" + format_g(sqrt(v), 5) + "\n"
    with open("work_mojo/sqrt.dat", "w") as f:
        f.write(text)

    # check: read the file back and print it
    with open("work_mojo/sqrt.dat", "r") as f:
        print(f.read(), end="")
    remove_work()
