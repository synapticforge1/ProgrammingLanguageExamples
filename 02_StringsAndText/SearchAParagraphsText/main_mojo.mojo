# Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed: the data path is relative (rsc/Traceback.txt); the example folder is the working directory.


def main() raises:
    var raw: String
    with open("rsc/Traceback.txt", "r") as f:
        raw = f.read()

    var marker = "Traceback (most recent call last):"
    for p in raw.split("\n\n"):
        var para = String(p)
        if para.find("SystemError") != -1:
            var index = para.find(marker)
            if index != -1:
                print(String(para[byte=index:]))
                print("----------------")
