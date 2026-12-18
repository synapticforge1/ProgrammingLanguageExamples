# Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Uses std.tempfile.NamedTemporaryFile (a random name in the OS temp folder); the module picks the name and creates the file.
from std.tempfile import NamedTemporaryFile
from std.os import remove
from std.os.path import exists


def main() raises:
    var f = NamedTemporaryFile(mode="rw", delete=False)
    var path = f.name
    print("Temporary file created exclusively - Exists:", String(exists(path)).lower())
    f.write("Hello, temporary file")
    _ = f.seek(0)
    print("Wrote and read back:", f.read())
    f.close()
    remove(path)
    print("Cleanup Check - Exists:", String(exists(path)).lower())
