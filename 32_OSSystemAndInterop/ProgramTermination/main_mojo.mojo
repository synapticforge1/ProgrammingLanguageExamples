# Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no exit hooks (no atexit), so the cleanup function is called just before exit(0) (D41).
from std.sys import exit


def cleanup():
    print("Cleanup: exit handler ran")


def main():
    var problem = True
    print("The program is running")
    if problem:
        print("A problem occurred: exiting early with status 0")
        cleanup()
        exit(0)
    print("This line won't be printed")
