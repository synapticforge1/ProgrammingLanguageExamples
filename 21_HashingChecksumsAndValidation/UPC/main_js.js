// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const LEFT_DIGITS = {
  "   ## #": 0, "  ##  #": 1, "  #  ##": 2, " #### #": 3, " #   ##": 4,
  " ##   #": 5, " # ####": 6, " ### ##": 7, " ## ###": 8, "   # ##": 9,
};

const RIGHT_DIGITS = Object.fromEntries(
  Object.entries(LEFT_DIGITS).map(([k, v]) => [
    k.replace(/ /g, "s").replace(/#/g, " ").replace(/s/g, "#"), v,
  ])
);

const END_SENTINEL = "# #";
const MID_SENTINEL = " # # ";

function decodeUpc(inputStr) {
  function decode(candidate) {
    let pos = 0;
    if (!candidate.startsWith(END_SENTINEL, pos)) return [false, []];
    pos += END_SENTINEL.length;

    const output = [];
    for (let i = 0; i < 6; i++) {
      const part = candidate.slice(pos, pos + 7);
      if (LEFT_DIGITS[part] === undefined) return [false, output];
      output.push(LEFT_DIGITS[part]);
      pos += 7;
    }

    if (!candidate.startsWith(MID_SENTINEL, pos)) return [false, output];
    pos += MID_SENTINEL.length;

    for (let i = 0; i < 6; i++) {
      const part = candidate.slice(pos, pos + 7);
      if (RIGHT_DIGITS[part] === undefined) return [false, output];
      output.push(RIGHT_DIGITS[part]);
      pos += 7;
    }

    if (!candidate.startsWith(END_SENTINEL, pos)) return [false, output];

    const sum = output.reduce((s, v, i) => s + (i % 2 === 0 ? v * 3 : v), 0);
    return [sum % 10 === 0, output];
  }

  const candidate = inputStr.trim();
  const [isValid, result] = decode(candidate);
  if (isValid) {
    console.log(`[${result.join(", ")}]`);
    return;
  }
  const [isValidRev, resultRev] = decode(candidate.split("").reverse().join(""));
  if (isValidRev) {
    console.log(`[${resultRev.join(", ")}] Upside down`);
  } else if (resultRev.length === 12) {
    console.log("Invalid checksum");
  } else {
    console.log("Invalid digit(s)");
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
