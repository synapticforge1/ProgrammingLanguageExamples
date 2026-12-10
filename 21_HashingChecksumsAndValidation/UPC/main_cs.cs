// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

var leftDigits = new Dictionary<string, int>
{
    ["   ## #"] = 0, ["  ##  #"] = 1, ["  #  ##"] = 2, [" #### #"] = 3, [" #   ##"] = 4,
    [" ##   #"] = 5, [" # ####"] = 6, [" ### ##"] = 7, [" ## ###"] = 8, ["   # ##"] = 9,
};

// right-hand digits are the left-hand ones with spaces and hashes swapped
var rightDigits = leftDigits.ToDictionary(
    e => new string(e.Key.Select(c => c == ' ' ? '#' : ' ').ToArray()),
    e => e.Value);

const string endSentinel = "# #";
const string midSentinel = " # # ";

string Part(string s, int pos, int len) =>
    pos + len <= s.Length ? s.Substring(pos, len) : "";

(bool, List<int>) Decode(string candidate)
{
    int pos = 0;
    var output = new List<int>();
    if (Part(candidate, pos, endSentinel.Length) != endSentinel) return (false, output);
    pos += endSentinel.Length;

    for (int i = 0; i < 6; i++)
    {
        if (!leftDigits.TryGetValue(Part(candidate, pos, 7), out int d)) return (false, output);
        output.Add(d);
        pos += 7;
    }

    if (Part(candidate, pos, midSentinel.Length) != midSentinel) return (false, output);
    pos += midSentinel.Length;

    for (int i = 0; i < 6; i++)
    {
        if (!rightDigits.TryGetValue(Part(candidate, pos, 7), out int d)) return (false, output);
        output.Add(d);
        pos += 7;
    }

    if (Part(candidate, pos, endSentinel.Length) != endSentinel) return (false, output);

    int sum = 0;
    for (int i = 0; i < output.Count; i++) sum += i % 2 == 0 ? output[i] * 3 : output[i];
    return (sum % 10 == 0, output);
}

void DecodeUpc(string input)
{
    var candidate = input.Trim();
    var (valid, result) = Decode(candidate);
    if (valid)
    {
        Console.WriteLine($"[{string.Join(", ", result)}]");
        return;
    }
    var (validRev, resultRev) = Decode(new string(candidate.Reverse().ToArray()));
    if (validRev) Console.WriteLine($"[{string.Join(", ", resultRev)}] Upside down");
    else if (resultRev.Count == 12) Console.WriteLine("Invalid checksum");
    else Console.WriteLine("Invalid digit(s)");
}

string[] barcodes =
{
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

foreach (var barcode in barcodes) DecodeUpc(barcode);
