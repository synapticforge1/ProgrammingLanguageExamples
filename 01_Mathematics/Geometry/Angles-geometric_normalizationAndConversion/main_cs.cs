// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: the task's twelfth angle 399, column width 16, each value printed by fmt as Python prints round(x, 4)). See ATTRIBUTION.md.
using System;
using System.Globalization;

public static class Angles
{
    public static void Main() => Print(-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1_000_000);

    // Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
    // double, its exact error e comes from Dekker's two-product (no fma needed).
    static string Fmt(double x) {
        double a = Math.Abs(x), p = a * 10000.0;
        double c = 134217729.0 * a, ah = c - (c - a), al = a - ah;
        double e = (ah * 10000.0 - p) + al * 10000.0;
        double r = Math.Floor(p), t = (p - r) - 0.5;
        long n = (long)r;
        if (t > 0 || (t == 0 && e > 0)) n++;
        else if (t == 0 && e == 0 && n % 2 == 1) n++;
        string frac = (n % 10000).ToString("D4", CultureInfo.InvariantCulture).TrimEnd('0');
        if (frac.Length == 0) frac = "0";
        return (x < 0 ? "-" : "") + (n / 10000).ToString(CultureInfo.InvariantCulture) + "." + frac;
    }

    public static void Print(params double[] angles) {
        string[] names = { "Degrees", "Gradians", "Mils", "Radians" };
        Func<double, string> rnd = Fmt;
        Func<double, double>[] normal = { NormalizeDeg, NormalizeGrad, NormalizeMil, NormalizeRad };

        Func<double, double>[,] convert = {
            { a => a, DegToGrad, DegToMil, DegToRad },
            { GradToDeg, a => a, GradToMil, GradToRad },
            { MilToDeg, MilToGrad, a => a, MilToRad },
            { RadToDeg, RadToGrad, RadToMil, a => a }
        };

        Console.WriteLine($@"{"Angle",-16}{"Normalized",-16}{"Unit",-16}{
            "Degrees",-16}{"Gradians",-16}{"Mils",-16}{"Radians"}");

        foreach (double angle in angles) {
            for (int i = 0; i < 4; i++) {
                double nAngle = normal[i](angle);

                Console.WriteLine($@"{
                    rnd(angle),-16}{
                    rnd(nAngle),-16}{
                    names[i],-16}{
                    rnd(convert[i, 0](nAngle)),-16}{
                    rnd(convert[i, 1](nAngle)),-16}{
                    rnd(convert[i, 2](nAngle)),-16}{
                    rnd(convert[i, 3](nAngle))}");
            }
        }
    }

    public static double NormalizeDeg(double angle) => Normalize(angle, 360);
    public static double NormalizeGrad(double angle) => Normalize(angle, 400);
    public static double NormalizeMil(double angle) => Normalize(angle, 6400);
    public static double NormalizeRad(double angle) => Normalize(angle, 2 * Math.PI);

    private static double Normalize(double angle, double N) {
        while (angle <= -N) angle += N;
        while (angle >= N) angle -= N;
        return angle;
    }

    public static double DegToGrad(double angle) => angle * 10 / 9;
    public static double DegToMil(double angle) => angle * 160 / 9;
    public static double DegToRad(double angle) => angle * Math.PI / 180;
    
    public static double GradToDeg(double angle) => angle * 9 / 10;
    public static double GradToMil(double angle) => angle * 16;
    public static double GradToRad(double angle) => angle * Math.PI / 200;
    
    public static double MilToDeg(double angle) => angle * 9 / 160;
    public static double MilToGrad(double angle) => angle / 16;
    public static double MilToRad(double angle) => angle * Math.PI / 3200;
    
    public static double RadToDeg(double angle) => angle * 180 / Math.PI;
    public static double RadToGrad(double angle) => angle * 200 / Math.PI;
    public static double RadToMil(double angle) => angle * 3200 / Math.PI;
}
