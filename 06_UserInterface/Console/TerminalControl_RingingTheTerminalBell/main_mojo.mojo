# Rosetta Code: Terminal control/Ringing the terminal bell - https://rosettacode.org/wiki/Terminal_control/Ringing_the_terminal_bell
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    print("\a")
