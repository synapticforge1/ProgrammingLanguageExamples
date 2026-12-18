# Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.os import listdir
from std.os.path import isdir


def walk(dir: String, rel: String, mut found: List[String]) raises:
    for name in listdir(dir):
        var sub = dir + "/" + name
        var shown = name if rel == "" else rel + "/" + name
        if isdir(sub):
            walk(sub, shown, found)
        elif name.endswith(".mp3"):
            found.append(shown)


def main() raises:
    var found: List[String] = []
    walk("rsc/music", "", found)
    sort(found)
    print("\n".join(found))
