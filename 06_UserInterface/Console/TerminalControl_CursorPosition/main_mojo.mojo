# Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def main():
    print("\x1b[6;3HHello")
