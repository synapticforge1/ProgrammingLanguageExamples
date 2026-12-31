// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error rounded to 14 significant digits, written like Python's repr, D74). See ATTRIBUTION.md.
using System;
using System.Globalization;

public class GoldenRatio {
    // 14 significant digits (D74; "E13" rounds the exact value, ties to even), in the form of Python's repr
    static string Fmt(double x) {
        string[] parts = x.ToString("E13", CultureInfo.InvariantCulture).Split('E');
        int e = int.Parse(parts[1], CultureInfo.InvariantCulture);
        string d = parts[0].Replace(".", "").Replace("-", "").TrimEnd('0');
        if (d.Length == 0) d = "0";
        string sign = x < 0 ? "-" : "";
        if (e < -4 || e >= 16) {
            string m = d.Length > 1 ? d[0] + "." + d.Substring(1) : d;
            return sign + m + "e" + (e < 0 ? "-" : "+") + (Math.Abs(e) < 10 ? "0" : "") + Math.Abs(e);
        }
        if (e < 0) return sign + "0." + new string('0', -e - 1) + d;
        if (d.Length <= e + 1) return sign + d + new string('0', e + 1 - d.Length) + ".0";
        return sign + d.Substring(0, e + 1) + "." + d.Substring(e + 1);
    }

    static void Iterate() {
        double oldPhi = 1.0, phi = 1.0, limit = 1e-5;
        int iters = 0;
        while (true) {
            phi = 1.0 + 1.0 / oldPhi;
            iters++;
            if (Math.Abs(phi - oldPhi) <= limit) break;
            oldPhi = phi;
        }
        Console.WriteLine($"Final value of phi : {Fmt(phi)}");
        double actualPhi = (1.0 + Math.Sqrt(5.0)) / 2.0;
        Console.WriteLine($"Number of iterations : {iters}");
        Console.WriteLine($"Error (approx) : {Fmt(phi - actualPhi)}");
    }

    public static void Main(string[] args) {
        Iterate();
    }
}
