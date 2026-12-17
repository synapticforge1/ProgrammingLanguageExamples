// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
using System;
using System.Text;

string loc = "";
foreach (var name in new[] { "LC_ALL", "LC_CTYPE", "LANG" })
{
    var v = Environment.GetEnvironmentVariable(name);
    if (!string.IsNullOrEmpty(v)) { loc = v; break; }
}
if (!loc.ToUpperInvariant().Contains("UTF"))
    Console.Error.WriteLine("Unicode support is not announced by the locale.");
var bytes = new UTF8Encoding(false).GetBytes("\u25b3\n");
using var stdout = Console.OpenStandardOutput();
stdout.Write(bytes, 0, bytes.Length);
stdout.Flush();
