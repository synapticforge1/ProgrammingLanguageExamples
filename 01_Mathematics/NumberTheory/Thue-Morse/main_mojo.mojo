# Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var m = String("0")
    print(m)
    for _ in range(6):
        var flipped = String()
        for c in m.as_bytes():
            flipped += "1" if c == 48 else "0"
        m = m + flipped
        print(m)
