// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

Console.OutputEncoding = new UTF8Encoding(false);

static (double, double, string) Sparkline(double[] numbers)
{
    const string bar = "▁▂▃▄▅▆▇█";
    double mn = numbers.Min(), mx = numbers.Max();
    double extent = mx - mn;
    var sp = new StringBuilder();
    foreach (var n in numbers)
        sp.Append(bar[Math.Min(bar.Length - 1, (int)((n - mn) / extent * bar.Length))]);
    return (mn, mx, sp.ToString());
}

foreach (var line in new[] {
    "0 0 1 1",
    " 0 1 19 20",
    " 0 999 4000 4999 7000 7999",
    "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1",
    "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 " })
{
    Console.Write("\nNumbers: " + line + "\n");
    var numbers = Regex.Split(line.Trim(), @"[\s,]+").Select(s => double.Parse(s, CultureInfo.InvariantCulture)).ToArray();
    var (mn, mx, sp) = Sparkline(numbers);
    Console.Write("  min: " + mn.ToString("F6", CultureInfo.InvariantCulture) + "; max: " + mx.ToString("F6", CultureInfo.InvariantCulture) + "\n");
    Console.Write("  " + sp + "\n");
}
