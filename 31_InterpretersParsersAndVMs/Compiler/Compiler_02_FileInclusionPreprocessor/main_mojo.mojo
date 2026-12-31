# Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library: the Python pattern \sinclude\("[^"]+"\)\s is matched by hand with find().
from std.sys import argv, stderr


def is_space(b: UInt8) -> Bool:
    return b == 32 or (b >= 9 and b <= 13)


def preprocess(text: String) raises -> String:
    var out = String()
    var data = text.as_bytes()
    var n = len(data)
    var marker = 'include("'
    var pos = 0  # start of text not yet copied
    var search = 0
    while True:
        var j = text.find(marker, search)
        if j < 0:
            break
        # whitespace before, and not already consumed by the previous match
        if j - 1 < pos or not is_space(data[j - 1]):
            search = j + 1
            continue
        var name_start = j + marker.byte_length()
        var q = text.find('"', name_start)
        # [^"]+ needs at least one character, then `")` and a whitespace
        if q < 0 or q == name_start:
            search = j + 1
            continue
        var after = q + 2
        if after >= n or data[q + 1] != 41 or not is_space(data[after]):
            search = j + 1
            continue
        var name = String(text[byte=name_start:q])
        var included = String()
        var ok = True
        try:
            with open(name, "r") as f:
                included = f.read()
        except e:
            print("Warning:", e, file=stderr)
            ok = False
        if ok:
            out += String(text[byte=pos : j - 1])
            out += String(text[byte = j - 1 : j])
            out += included
            out += String(text[byte = after : after + 1])
            pos = after + 1
            search = pos
        else:
            search = j + 1
    out += String(text[byte=pos:n])
    return out


def main() raises:
    var args = argv()
    var infile = String(args[1]) if len(args) > 1 else String("rsc/input.txt")
    var input_text = String()
    with open(infile, "r") as f:
        input_text = f.read()
    var output = preprocess(input_text)
    if len(args) > 2:
        with open(String(args[2]), "w") as f:
            f.write(output)
    else:
        print(output, end="")
