// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Globalization;

var x1 = new I(100, 1.1);
var x2 = new I(200, 2.2);
var y1 = new I(50, 1.2);
var y2 = new I(100, 2.3);

Console.WriteLine("Distance between points");
Console.WriteLine($"  p1: ({x1}, {y1})");
Console.WriteLine($"  and p2: ({x2}, {y2})");
Console.WriteLine($"  = {Distance((x1, y1), (x2, y2))}");

static I Distance((I, I) p1, (I, I) p2)
{
    var dx = p1.Item1 - p2.Item1;
    var dy = p1.Item2 - p2.Item2;
    return (dx.Pow(2) + dy.Pow(2)).Pow(0.5);
}

// An uncertain number: a value with a one-sigma error (Delta). An operand is another I or a plain double.
record I(double Value, double Delta)
{
    public double Delta { get; } = Math.Abs(Delta);

    public I Reciprocal() => new I(1.0 / Value, Delta / (Value * Value));

    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers (D74: the last digits of the full values depend on the math library)
    static string Fmt(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    public override string ToString() =>
        "I(value=" + Fmt(Value) + ", delta=" + Fmt(Delta) + ")";

    public static I operator -(I a) => new I(-a.Value, a.Delta);
    public static I operator +(I a, I b) => new I(a.Value + b.Value, Math.Sqrt(a.Delta * a.Delta + b.Delta * b.Delta));
    public static I operator +(I a, double c) => new I(a.Value + c, a.Delta);
    public static I operator +(double c, I a) => a + c;
    public static I operator -(I a, I b) => a + (-b);
    public static I operator -(I a, double c) => a + (-c);
    public static I operator -(double c, I a) => (-a) + c;
    public static I operator *(I a, I b)
    {
        var f = a.Value * b.Value;
        var p = a.Delta / a.Value;
        var q = b.Delta / b.Value;
        return new I(f, f * Math.Sqrt(p * p + q * q));
    }
    public static I operator *(I a, double c) => new I(a.Value * c, a.Delta * c);
    public static I operator *(double c, I a) => a * c;
    public static I operator /(I a, I b) => a * b.Reciprocal();
    public static I operator /(I a, double c) => new I(a.Value / c, a.Delta / c);
    public static I operator /(double c, I a) => c * a.Reciprocal();

    public I Pow(double c)
    {
        var f = Math.Pow(Value, c);
        return new I(f, f * c * (Delta / Value));
    }
}
