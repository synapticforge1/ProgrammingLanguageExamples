// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const leftDigits = {
  "   ## #": 0, "  ##  #": 1, "  #  ##": 2, " #### #": 3, " #   ##": 4,
  " ##   #": 5, " # ####": 6, " ### ##": 7, " ## ###": 8, "   # ##": 9,
};

String swapSpaceAndHash(String s) =>
    s.split("").map((c) => c == " " ? "#" : (c == "#" ? " " : c)).join();

final rightDigits = {
  for (final e in leftDigits.entries) swapSpaceAndHash(e.key): e.value
};

const endSentinel = "# #";
const midSentinel = " # # ";

// Returns (valid, digits read so far).
(bool, List<int>) decode(String candidate) {
  var pos = 0;
  if (!candidate.startsWith(endSentinel, pos)) return (false, []);
  pos += endSentinel.length;

  final output = <int>[];
  for (var i = 0; i < 6; i++) {
    final part = pos + 7 <= candidate.length ? candidate.substring(pos, pos + 7) : "";
    final d = leftDigits[part];
    if (d == null) return (false, output);
    output.add(d);
    pos += 7;
  }

  if (!candidate.startsWith(midSentinel, pos)) return (false, output);
  pos += midSentinel.length;

  for (var i = 0; i < 6; i++) {
    final part = pos + 7 <= candidate.length ? candidate.substring(pos, pos + 7) : "";
    final d = rightDigits[part];
    if (d == null) return (false, output);
    output.add(d);
    pos += 7;
  }

  if (!candidate.startsWith(endSentinel, pos)) return (false, output);

  var sum = 0;
  for (var i = 0; i < output.length; i++) {
    sum += i % 2 == 0 ? output[i] * 3 : output[i];
  }
  return (sum % 10 == 0, output);
}

void decodeUpc(String input) {
  final candidate = input.trim();
  final (valid, result) = decode(candidate);
  if (valid) {
    print(result);
    return;
  }
  final (validRev, resultRev) = decode(candidate.split("").reversed.join());
  if (validRev) {
    print("$resultRev Upside down");
  } else if (resultRev.length == 12) {
    print("Invalid checksum");
  } else {
    print("Invalid digit(s)");
  }
}

void main() {
  final barcodes = [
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
}
