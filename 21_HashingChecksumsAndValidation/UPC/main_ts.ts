// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const LEFT_DIGITS: Record<string, number> = {
  "   ## #": 0, "  ##  #": 1, "  #  ##": 2, " #### #": 3, " #   ##": 4,
  " ##   #": 5, " # ####": 6, " ### ##": 7, " ## ###": 8, "   # ##": 9,
};

const RIGHT_DIGITS: Record<string, number> = Object.fromEntries(
  Object.entries(LEFT_DIGITS).map(([k, v]) => [
    k.replace(/ /g, 's').replace(/#/g, ' ').replace(/s/g, '#'), v
  ])
);

const END_SENTINEL = "# #";
const MID_SENTINEL = " # # ";

function formatList(arr: number[]): string {
  return `[${arr.join(", ")}]`;
}

function decodeUpc(inputStr: string) {
  function decode(candidate: string): [boolean, number[]] {
    let pos = 0;
    if (!candidate.startsWith(END_SENTINEL, pos)) return [false, []];
    pos += END_SENTINEL.length;

    const output: number[] = [];
    for (let i = 0; i < 6; i++) {
      const part = candidate.slice(pos, pos + 7);
      if (LEFT_DIGITS[part] !== undefined) {
        output.push(LEFT_DIGITS[part]);
        pos += 7;
      } else return [false, output];
    }

    if (!candidate.slice(pos).startsWith(MID_SENTINEL)) return [false, output];
    pos += MID_SENTINEL.length;

    for (let i = 0; i < 6; i++) {
      const part = candidate.slice(pos, pos + 7);
      if (RIGHT_DIGITS[part] !== undefined) {
        output.push(RIGHT_DIGITS[part]);
        pos += 7;
      } else return [false, output];
    }

    if (!candidate.slice(pos).startsWith(END_SENTINEL)) return [false, output];
    
    // Checksum logic from Python
    const sumDigits = output.reduce((sum, v, i) => sum + (i % 2 === 0 ? v * 3 : v), 0);
    return [sumDigits % 10 === 0, output];
  }

  const candidate = inputStr.trim();
  let [isValid, result] = decode(candidate);
  
  if (isValid) {
    console.log(formatList(result));
  } else {
    const reversed = candidate.split("").reverse().join("");
    let [isValidRev, resultRev] = decode(reversed);
    if (isValidRev) {
      console.log(`${formatList(resultRev)} Upside down`);
    } else {
      // Determine error message based on result length
      const finalResult = result.length >= resultRev.length ? result : resultRev;
      if (finalResult.length === 12) {
        console.log("Invalid checksum");
      } else {
        console.log("Invalid digit(s)");
      }
    }
  }
}

const barcodes = [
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
];

barcodes.forEach(decodeUpc);