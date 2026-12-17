# Rosetta Code: Stem-and-leaf plot - https://rosettacode.org/wiki/Stem-and-leaf_plot
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Stems are padded to a common width and every stem from the lowest to the highest is printed, as in main_py.py.


def pad_left(s: String, width: Int) -> String:
    var out = s
    while out.byte_length() < width:
        out = " " + out
    return out


def pad_zero(s: String, width: Int) -> String:
    var out = s
    while out.byte_length() < width:
        out = "0" + out
    return out


def stemplot(mut data: List[Int], interval: Int) -> String:
    sort(data)
    var stems = List[Int]()
    var leafs = List[Int]()
    for v in data:
        stems.append(v // interval)
        leafs.append(v % interval)
    var stemwidth = 0
    var leafwidth = 0
    var min_stem = stems[0]
    for i in range(len(stems)):
        stemwidth = max(stemwidth, String(stems[i]).byte_length())
        leafwidth = max(leafwidth, String(leafs[i]).byte_length())
        min_stem = min(min_stem, stems[i])
    var laststem = min_stem - 1
    var out = String()
    for i in range(len(stems)):
        while laststem < stems[i]:
            laststem += 1
            out += "\n" + pad_left(String(laststem), stemwidth) + " |"
        out += " " + pad_zero(String(leafs[i]), leafwidth)
    out += "\n\nKey:\n Stem multiplier: " + String(interval)
    out += "\n X | Y  =>  " + String(interval) + "*X+Y\n"
    return out


def main():
    var data: List[Int] = [
        12, 127, 28, 42, 39, 113, 42, 18, 44, 118, 44, 37, 113, 124, 37,
        48, 127, 36, 29, 31, 125, 139, 131, 115, 105, 132, 104, 123, 35,
        113, 122, 42, 117, 119, 58, 109, 23, 105, 63, 27, 44, 105, 99,
        41, 128, 121, 116, 125, 32, 61, 37, 127, 29, 113, 121, 58, 114,
        126, 53, 114, 96, 25, 109, 7, 31, 141, 46, 13, 27, 43, 117, 116,
        27, 7, 68, 40, 31, 115, 124, 42, 128, 52, 71, 118, 117, 38, 27,
        106, 33, 117, 116, 111, 40, 119, 47, 105, 57, 122, 109, 124, 115,
        43, 120, 43, 27, 27, 18, 28, 48, 125, 107, 114, 34, 133, 45, 120,
        30, 127, 31, 116, 146,
    ]
    print(stemplot(data, 10))
