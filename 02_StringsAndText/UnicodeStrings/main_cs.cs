// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_ts.ts (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;

string u = "abcdé";
// EnumerateRunes yields code points (u[^1] would give a UTF-16 unit)
Console.WriteLine(u.EnumerateRunes().Last().Value);
