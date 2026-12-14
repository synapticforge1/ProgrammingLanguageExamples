// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System.Globalization;

var p = new Point(1.0, 2.5);
Console.WriteLine($"x={p.x.ToString("F1", CultureInfo.InvariantCulture)}, y={p.y.ToString("F1", CultureInfo.InvariantCulture)}");

struct Point
{
  public double x, y;
  public Point(double x, double y) {
    this.x = x;
    this.y = y;
  }
}
