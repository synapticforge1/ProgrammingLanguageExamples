// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). The RC code uses decimal; double is used here so every language gets the same digits, and the RC "optimal solution" fold (% 360 then +-360) is the one kept. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
double[][] data = {
    new double[] { 20, 45 },
    new double[] { -45, 45 },
    new double[] { -85, 90 },
    new double[] { -95, 90 },
    new double[] { -45, 125 },
    new double[] { -45, 145 },
    new double[] { 29.4803, -88.6381 },
    new double[] { -78.3251, -159.036 },
    new double[] { -70099.74233810938, 29840.67437876723 },
    new double[] { -165313.6666297357, 33693.9894517456 },
    new double[] { 1174.8380510598456, -154146.66490124757 },
    new double[] { 60175.77306795546, 42213.07192354373 },
};
Console.WriteLine(".-------- b1 --------.-------- b2 --------.-------- db --------.");
foreach (var d in data)
    Console.WriteLine("| " + Fmt(d[0]) + "| " + Fmt(d[1]) + "| " + Fmt(Delta_Bearing(d[0], d[1])) + "|");

static string Fmt(double x) => x.ToString("F11", CultureInfo.InvariantCulture).PadLeft(19);

static double Delta_Bearing(double b1, double b2)
{
    double d = (b2 - b1) % 360;

    if (d >= 180)
        d -= 360;
    else if (d < -180)
        d += 360;

    return d;
}
