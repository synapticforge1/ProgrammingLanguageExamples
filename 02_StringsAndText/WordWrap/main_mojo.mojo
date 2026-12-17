# Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed: Mojo has no textwrap module, so a greedy first-fit wrap is written by hand (whitespace runs inside a line are kept, dropped at a break, as textwrap does).


def wrap(text: String, width: Int) -> String:
    var lines: List[String] = []
    var line = String("")
    var ws = String("")
    var word = String("")
    var chars: List[String] = []
    for c in text.codepoints():
        chars.append(String(c))
    chars.append(" ")  # sentinel to flush the last word
    for ch in chars:
        if ch == " " or ch == "\n" or ch == "\t":
            if word.byte_length() > 0:
                if line.byte_length() == 0:
                    line = word
                elif line.byte_length() + ws.byte_length() + word.byte_length() <= width:
                    line += ws + word
                else:
                    lines.append(line)
                    line = word
                word = String("")
                ws = String("")
            ws += " "
        else:
            word += ch
    if line.byte_length() > 0:
        lines.append(line)
    var out = String("")
    for i in range(len(lines)):
        if i > 0:
            out += "\n"
        out += lines[i]
    return out


def main():
    var txt = String(
        "Reformat the single paragraph in 'text' to fit in lines of no more\n"
        "than 'width' columns, and return a new string containing the entire\n"
        "wrapped paragraph.  As with wrap(), tabs are expanded and other\n"
        "whitespace characters converted to space.  See TextWrapper class for\n"
        "available keyword args to customize wrapping behaviour."
    )
    print(wrap(txt, 75))
    print()
    print(wrap(txt, 45))
    print()
    print(wrap(txt, 85))
