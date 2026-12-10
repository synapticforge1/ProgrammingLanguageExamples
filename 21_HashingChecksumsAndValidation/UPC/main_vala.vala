// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string[] LEFT_DIGITS = {
  "   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
  " ##   #", " # ####", " ### ##", " ## ###", "   # ##"
};
const string END_SENTINEL = "# #";
const string MID_SENTINEL = " # # ";

// Left-hand patterns are as listed; right-hand ones have spaces and hashes swapped.
int lookup(string part, bool right) {
  if (part.length != 7) return -1;
  for (int d = 0; d < 10; d++) {
    var pat = new StringBuilder();
    for (int i = 0; i < 7; i++) {
      char c = LEFT_DIGITS[d][i];
      if (right) c = (c == ' ') ? '#' : ' ';
      pat.append_c(c);
    }
    if (pat.str == part) return d;
  }
  return -1;
}

string take(string s, int pos, int len) {
  return (pos + len <= s.length) ? s.substring(pos, len) : "";
}

// Returns true for a valid code; count is the number of digits read.
bool decode(string candidate, int[] output, out int count) {
  int pos = 0;
  count = 0;
  if (take(candidate, pos, END_SENTINEL.length) != END_SENTINEL) return false;
  pos += END_SENTINEL.length;

  for (int i = 0; i < 6; i++) {
    int d = lookup(take(candidate, pos, 7), false);
    if (d < 0) return false;
    output[count++] = d;
    pos += 7;
  }

  if (take(candidate, pos, MID_SENTINEL.length) != MID_SENTINEL) return false;
  pos += MID_SENTINEL.length;

  for (int i = 0; i < 6; i++) {
    int d = lookup(take(candidate, pos, 7), true);
    if (d < 0) return false;
    output[count++] = d;
    pos += 7;
  }

  if (take(candidate, pos, END_SENTINEL.length) != END_SENTINEL) return false;

  int sum = 0;
  for (int i = 0; i < count; i++) sum += (i % 2 == 0) ? output[i] * 3 : output[i];
  return sum % 10 == 0;
}

string list_string(int[] digits, int count) {
  var sb = new StringBuilder("[");
  for (int i = 0; i < count; i++) sb.append_printf("%s%d", i == 0 ? "" : ", ", digits[i]);
  sb.append("]");
  return sb.str;
}

string reverse_string(string s) {
  var sb = new StringBuilder();
  for (int i = s.length - 1; i >= 0; i--) sb.append_c(s[i]);
  return sb.str;
}

void decode_upc(string input) {
  int[] digits = new int[12];
  int count;
  string candidate = input.strip();
  if (decode(candidate, digits, out count)) {
    print("%s\n", list_string(digits, count));
    return;
  }
  if (decode(reverse_string(candidate), digits, out count)) {
    print("%s Upside down\n", list_string(digits, count));
  } else if (count == 12) {
    print("Invalid checksum\n");
  } else {
    print("Invalid digit(s)\n");
  }
}

void main() {
  string[] barcodes = {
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
  };
  foreach (string barcode in barcodes) decode_upc(barcode);
}
