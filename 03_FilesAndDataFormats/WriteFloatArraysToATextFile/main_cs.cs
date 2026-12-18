// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to work in work_cs/ (D82); C#'s G format writes "1E+11", so formatG builds C's %g from the custom e format; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.IO;
using System.Threading;

// Windows can briefly hold a deleted file, so removal retries.
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (Directory.Exists("work_cs")) Thread.Sleep(20);
    }
}

static string Strip(string s) => s.Contains('.') ? s.TrimEnd('0').TrimEnd('.') : s;

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
static string FormatG(double v, int prec)
{
    string[] parts = v.ToString("0." + new string('0', prec - 1) + "e+00", CultureInfo.InvariantCulture).Split('e');
    int exp = int.Parse(parts[1], CultureInfo.InvariantCulture);
    if (exp < -4 || exp >= prec)
        return Strip(parts[0]) + "e" + (exp < 0 ? "-" : "+") + Math.Abs(exp).ToString("00");
    return Strip(v.ToString("F" + (prec - 1 - exp), CultureInfo.InvariantCulture));
}

RemoveWork();
Directory.CreateDirectory("work_cs");

var x = new double[] { 1, 2, 3, 1e11 };
var y = new double[] { 1, 1.4142135623730951, 1.7320508075688772, 316227.76601683791 };

int xprecision = 3;
int yprecision = 5;

using (var outf = new StreamWriter("work_cs/sqrt.dat"))
    for (int i = 0; i < x.Length; i++)
        outf.Write(FormatG(x[i], xprecision) + "\t" + FormatG(y[i], yprecision) + "\n");

// check: read the file back and print it
Console.Write(File.ReadAllText("work_cs/sqrt.dat"));
RemoveWork();
