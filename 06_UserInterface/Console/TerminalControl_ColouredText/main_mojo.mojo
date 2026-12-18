# Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Raw ANSI codes written directly, as in main_py.py (D65); NO_COLOR is ignored on purpose.


def code(n: Int) -> String:
    return "\x1b[" + String(n) + "m"


def main():
    var reset = code(0)
    var red = code(31)
    var yellow = code(33)
    var green = code(32)
    var blue = code(34)
    var magenta = code(35)
    var cyan = code(36)
    var bg_blue = code(44)
    var bg_yellow = code(43)
    var bright = code(1)
    var normal = code(22)

    print(red + "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" + reset)
    print(bg_blue + yellow + "What a cute console!" + reset)
    print("This is an " + bright + "important" + normal + " word" + reset)
    print(yellow + "Rosetta Code!" + reset)
    print(cyan + "Rosetta Code!" + reset)
    print(green + "Rosetta Code!" + reset)
    print(magenta + "Rosetta Code!" + reset)
    print(bg_yellow + blue + bright + " " * 40 + " == Good Bye!" + reset)
