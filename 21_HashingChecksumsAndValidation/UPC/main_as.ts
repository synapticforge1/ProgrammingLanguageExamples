// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const LEFT_DIGITS: string[] = [
  "   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
  " ##   #", " # ####", " ### ##", " ## ###", "   # ##",
];

// right-hand digits are the left-hand ones with spaces and hashes swapped
function flip(s: string): string {
  let r = "";
  for (let i = 0; i < s.length; i++) r += s.charAt(i) == " " ? "#" : " ";
  return r;
}

const RIGHT_DIGITS: string[] = [];
for (let i = 0; i < LEFT_DIGITS.length; i++) RIGHT_DIGITS.push(flip(LEFT_DIGITS[i]));

const END_SENTINEL = "# #";
const MID_SENTINEL = " # # ";

function formatList(arr: i32[]): string {
  let s = "[";
  for (let i = 0; i < arr.length; i++) {
    if (i > 0) s += ", ";
    s += arr[i].toString();
  }
  return s + "]";
}

// returns the digits read; valid is set in the global below
let valid = false;

function decode(candidate: string): i32[] {
  const output: i32[] = [];
  valid = false;
  let pos = 0;
  if (candidate.substr(pos, END_SENTINEL.length) != END_SENTINEL) return output;
  pos += END_SENTINEL.length;

  for (let i = 0; i < 6; i++) {
    const d = LEFT_DIGITS.indexOf(candidate.substr(pos, 7));
    if (d < 0) return output;
    output.push(d);
    pos += 7;
  }

  if (candidate.substr(pos, MID_SENTINEL.length) != MID_SENTINEL) return output;
  pos += MID_SENTINEL.length;

  for (let i = 0; i < 6; i++) {
    const d = RIGHT_DIGITS.indexOf(candidate.substr(pos, 7));
    if (d < 0) return output;
    output.push(d);
    pos += 7;
  }

  if (candidate.substr(pos, END_SENTINEL.length) != END_SENTINEL) return output;

  let sum = 0;
  for (let i = 0; i < output.length; i++) sum += i % 2 == 0 ? output[i] * 3 : output[i];
  valid = sum % 10 == 0;
  return output;
}

function reverse(s: string): string {
  let r = "";
  for (let i = s.length - 1; i >= 0; i--) r += s.charAt(i);
  return r;
}

function decodeUpc(inputStr: string): void {
  const candidate = inputStr.trim();
  const result = decode(candidate);
  if (valid) {
    console.log(formatList(result));
    return;
  }
  const resultRev = decode(reverse(candidate));
  if (valid) {
    console.log(formatList(resultRev) + " Upside down");
  } else {
    // the longer partial result decides which message is shown
    const finalLen = result.length >= resultRev.length ? result.length : resultRev.length;
    if (finalLen == 12) console.log("Invalid checksum");
    else console.log("Invalid digit(s)");
  }
}

const barcodes: string[] = [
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

for (let i = 0; i < barcodes.length; i++) decodeUpc(barcodes[i]);
