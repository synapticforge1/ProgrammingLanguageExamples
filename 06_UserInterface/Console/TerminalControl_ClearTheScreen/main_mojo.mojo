# Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D65): writes the ANSI clear-screen and cursor-home codes instead of running a clear command, so the bytes are the same in every language and verify can compare them.


def main():
    print("\x1b[2J\x1b[H", end="")
