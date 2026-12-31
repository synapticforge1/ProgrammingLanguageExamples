// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static string Bits(uint x) => Convert.ToString(x, 2).PadLeft(32, '0');

foreach (int n in new int[] { 0, 1, -1, 42, -42, 2147483647, int.MinValue })
{
    uint b = unchecked((uint)n);
    uint flipped = ~b;
    uint plusOne = unchecked(flipped + 1);
    Console.WriteLine($"n={n} bits={Bits(b)} flipped={Bits(flipped)} plus_one={Bits(plusOne)} result={unchecked((int)plusOne)}");
}
