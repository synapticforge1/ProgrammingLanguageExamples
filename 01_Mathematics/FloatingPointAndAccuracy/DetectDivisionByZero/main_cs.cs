// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
using System;

static string DivCheck(int x, int y)
{
    try {
        int z = x / y;
    } catch (DivideByZeroException) {
        return "Attempt to divide by zero";
    }
    string s = ((double)x / y).ToString(System.Globalization.CultureInfo.InvariantCulture);
    return s.Contains('.') ? s : s + ".0";
}

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
Console.WriteLine(DivCheck(0, 40));
Console.WriteLine(DivCheck(40, 0));
