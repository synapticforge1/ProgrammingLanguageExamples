# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: input() in Mojo 1.2 loses every line after the first on redirected stdin, so all of stdin is read once
# and handed out line by line, like Python's input().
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


def menu(lst: List[String], lines: List[String], mut next_line: Int) raises -> String:
    if len(lst) == 0:
        return ""
    var n = len(lst)
    while True:
        print("\n   M E N U\n")
        for i in range(n):
            print(String(i + 1) + ": " + lst[i])
        print("\nEnter your choice 1 - " + String(n) + " : ", end="")
        if next_line >= len(lines):
            # Python would raise EOFError here; end the program instead.
            return "Exit"
        var raw = String(lines[next_line])
        next_line += 1
        var text = String(raw.strip())
        try:
            var index = atol(text)
            if 1 <= index and index <= n:
                return lst[index - 1]
        except:
            pass


def main() raises:
    var all_lines = read_all_stdin().split("\n")
    var lines: List[String] = []
    for l in all_lines:
        lines.append(String(l))
    if len(lines) > 0 and lines[len(lines) - 1].byte_length() == 0:
        _ = lines.pop()
    var next_line = 0

    # Added "Exit" to the list
    var lst: List[String] = ["fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"]

    # Created a loop to keep the menu running
    while True:
        var choice = menu(lst, lines, next_line)

        if choice == "Exit":
            print("\nGoodbye!")
            break

        print("\nYou chose : " + choice)
