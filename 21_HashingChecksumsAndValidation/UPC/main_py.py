# Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
LEFT_DIGITS = {
    "   ## #": 0,
    "  ##  #": 1,
    "  #  ##": 2,
    " #### #": 3,
    " #   ##": 4,
    " ##   #": 5,
    " # ####": 6,
    " ### ##": 7,
    " ## ###": 8,
    "   # ##": 9
}
RIGHT_DIGITS = {k.replace(' ', 's').replace('#', ' ').replace('s', '#'): v for k, v in LEFT_DIGITS.items()}

END_SENTINEL = "# #"
MID_SENTINEL = " # # "

def decode_upc(input_str):
    def decode(candidate):
        pos = 0
        part = candidate[pos:pos+len(END_SENTINEL)]
        if part == END_SENTINEL:
            pos += len(END_SENTINEL)
        else:
            return False, []

        output = []
        for _ in range(6):
            part = candidate[pos:pos+7]
            pos += 7

            if part in LEFT_DIGITS:
                output.append(LEFT_DIGITS.get(part, -1))
            else:
                return False, output

        part = candidate[pos:pos+len(MID_SENTINEL)]
        if part == MID_SENTINEL:
            pos += len(MID_SENTINEL)
        else:
            return False, output

        for _ in range(6):
            part = candidate[pos:pos+7]
            pos += 7

            if part in RIGHT_DIGITS:
                output.append(RIGHT_DIGITS.get(part, -1))
            else:
                return False, output

        part = candidate[pos:pos+len(END_SENTINEL)]
        if part == END_SENTINEL:
            pos += len(END_SENTINEL)
        else:
            return False, output

        sum_digits = sum(v * 3 if i % 2 == 0 else v for i, v in enumerate(output))
        return sum_digits % 10 == 0, output

    candidate = input_str.strip()

    is_valid, result = decode(candidate)
    if is_valid:
        print(result)
    else:
        is_valid, result = decode(candidate[::-1])
        if is_valid:
            print(result, "Upside down")
        else:
            if len(result) == 12:
                print("Invalid checksum")
            else:
                print("Invalid digit(s)")

if __name__ == "__main__":
    barcodes = [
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