// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
using System.Globalization;

static double Mom(double w, double l) => w * l * l / 8;

foreach (var (w, l) in new[] { (100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5) })
{
    Console.WriteLine(string.Format(CultureInfo.InvariantCulture,
        "w = {0:F6}, l = {1:F6}: moment = {2:F6}", w, l, Mom(w, l)));
}
