# Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

comptime END_SENTINEL = "# #"
comptime MID_SENTINEL = " # # "


def left_codes() -> List[String]:
    return [
        "   ## #",
        "  ##  #",
        "  #  ##",
        " #### #",
        " #   ##",
        " ##   #",
        " # ####",
        " ### ##",
        " ## ###",
        "   # ##",
    ]


def swap_bars(s: String) -> String:
    var out = String()
    for b in s.as_bytes():
        if b == 32:
            out += "#"
        else:
            out += " "
    return out^


def find_digit(codes: List[String], part: String) -> Int:
    for i in range(len(codes)):
        if codes[i] == part:
            return i
    return -1


def take(s: String, pos: Int, n: Int) -> String:
    # Python-style slice s[pos:pos+n], clipped to the string.
    var total = s.byte_length()
    var stop = pos + n
    if stop > total:
        stop = total
    if pos >= stop:
        return String()
    return String(s[byte=pos:stop])


def decode(candidate: String, mut output: List[Int]) -> Bool:
    var left = left_codes()
    var right = List[String]()
    for c in left:
        right.append(swap_bars(c))
    var pos = 0
    if take(candidate, pos, 3) == END_SENTINEL:
        pos += 3
    else:
        return False
    for _ in range(6):
        var d = find_digit(left, take(candidate, pos, 7))
        pos += 7
        if d < 0:
            return False
        output.append(d)
    if take(candidate, pos, 5) == MID_SENTINEL:
        pos += 5
    else:
        return False
    for _ in range(6):
        var d = find_digit(right, take(candidate, pos, 7))
        pos += 7
        if d < 0:
            return False
        output.append(d)
    if take(candidate, pos, 3) == END_SENTINEL:
        pos += 3
    else:
        return False
    var total = 0
    for i in range(len(output)):
        total += output[i] * 3 if i % 2 == 0 else output[i]
    return total % 10 == 0


def reverse(s: String) -> String:
    var bytes = List[UInt8]()
    for b in s.as_bytes():
        bytes.append(b)
    bytes.reverse()
    return String(unsafe_from_utf8=bytes)


def decode_upc(input_str: String):
    var candidate = String(input_str.strip())
    var result = List[Int]()
    if decode(candidate, result):
        print(result)
        return
    result = List[Int]()
    if decode(reverse(candidate), result):
        print(result, "Upside down")
        return
    if len(result) == 12:
        print("Invalid checksum")
    else:
        print("Invalid digit(s)")


def main():
    var barcodes: List[String] = [
        "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       ",
        "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         ",
        "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         ",
        "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        ",
        "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          ",
        "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         ",
        "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        ",
        "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         ",
        "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       ",
        "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         ",
    ]
    for barcode in barcodes:
        decode_upc(barcode)
