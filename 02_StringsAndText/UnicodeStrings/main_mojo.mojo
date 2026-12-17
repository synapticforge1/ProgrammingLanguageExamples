# Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def main():
    var u = "abcdé"
    var last = 0
    for cp in u.codepoints():
        last = Int(cp.to_u32())
    print(last)
