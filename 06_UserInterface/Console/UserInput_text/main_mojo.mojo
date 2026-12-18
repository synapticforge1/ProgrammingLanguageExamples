# Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: input() in Mojo 1.2 loses the lines after the first on redirected stdin, so all of stdin is read once
# and handed out line by line.
from std.sys import stdin


def read_all_stdin() raises -> String:
    var data: List[UInt8] = []
    var buf = List[UInt8](length=4096, fill=0)
    var fd = stdin
    while True:
        var n = fd.read_bytes(Span(buf))
        if n <= 0:
            break
        for i in range(n):
            data.append(buf[i])
    return String(unsafe_from_utf8=data)


def main() raises:
    var lines = read_all_stdin().split("\n")
    var pos = 0
    try:
        print("Enter a Number: ", end="")
        var number_input = String(lines[pos]) if pos < len(lines) else String("")
        pos += 1
        var number = atol(number_input)

        print("Enter a String: ", end="")
        var string = String(lines[pos]) if pos < len(lines) else String("")
        pos += 1

        print("\n--- Results ---")
        print("Your input:\n", number, string)
    except:
        print("Error: Please enter a valid integer for the number.")
