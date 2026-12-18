# Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no "%f" format spec, so fixed 6-decimal printing is a small helper; the regex split on whitespace
# and commas is replace(",", " ").split().

def bars() -> List[String]:
    return ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]


# re.split(r'[\s,]+', line.strip()): commas become spaces, then split() on runs of whitespace
def split_numbers(line: String) raises -> List[Float64]:
    return [atof(t) for t in line.replace(",", " ").split()]


def fixed6(x: Float64) -> String:
    var neg = x < 0
    var v = -x if neg else x
    var scaled = Int(round(v * 1000000.0))
    var ip = scaled // 1000000
    var fp = String(scaled % 1000000)
    while fp.byte_length() < 6:
        fp = "0" + fp
    return ("-" if neg else "") + String(ip) + "." + fp


def sparkline(numbers: List[Float64]) -> String:
    var mn = numbers[0]
    var mx = numbers[0]
    for n in numbers:
        if n < mn:
            mn = n
        if n > mx:
            mx = n
    var extent = mx - mn
    var bar = bars()
    var barcount = len(bar)
    var sp = String()
    for n in numbers:
        var idx = Int((n - mn) / extent * Float64(barcount))
        if idx > barcount - 1:
            idx = barcount - 1
        sp += bar[idx]
    return sp^


def main() raises:
    var lines: List[String] = [
        "0 0 1 1",
        " 0 1 19 20",
        " 0 999 4000 4999 7000 7999",
        "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1",
        "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ",
    ]
    for line in lines:
        print("\nNumbers:", line)
        var numbers = split_numbers(line)
        var mn = numbers[0]
        var mx = numbers[0]
        for n in numbers:
            if n < mn:
                mn = n
            if n > mx:
                mx = n
        print("  min: " + fixed6(mn) + "; max: " + fixed6(mx))
        print("  " + sparkline(numbers))
