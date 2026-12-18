# Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D65): the one-second sleeps are removed (no waits); the escape bytes and countdown lines are unchanged.


def main():
    print("\x1b[?1049h\x1b[H")
    print("Alternate buffer!")

    for i in range(5, 0, -1):
        print("Going back in:", i)

    print("\x1b[?1049l")
