// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC program reads each number from the keyboard; here the values are fixed, and infinity is rejected as main_py.py does.
using System;
using System.Linq;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);

// Same test as the RC program: a number is an integer when rounding it leaves it unchanged
static bool IsInteger(double number, double imag = 0)
{
    if (imag != 0)
        return false;
    if (double.IsNaN(number) || double.IsInfinity(number))
        return false;
    return Math.Round(number, 0).ToString() == number.ToString();
}

static string Py(bool b) => b ? "True" : "False";

(double, double)[] list = { (1.0, 0), (2, 0), (3.0, 0.0), (4.1, 0), (3, 4), (5.6, 0) };
Console.WriteLine("[" + string.Join(", ", list.Select(c => Py(IsInteger(c.Item1, c.Item2)))) + "]");

Console.WriteLine(Py(IsInteger(25.000000)));
Console.WriteLine(Py(IsInteger(24.999999)));
Console.WriteLine(Py(IsInteger(25.000100)));
Console.WriteLine(Py(IsInteger(-2.1e120)));
Console.WriteLine(Py(IsInteger(-5e-2)));
Console.WriteLine(Py(IsInteger(double.NaN)));
Console.WriteLine(Py(IsInteger(double.PositiveInfinity)));
Console.WriteLine(Py(IsInteger(5.0, 0.0)));
Console.WriteLine(Py(IsInteger(5, -5)));
