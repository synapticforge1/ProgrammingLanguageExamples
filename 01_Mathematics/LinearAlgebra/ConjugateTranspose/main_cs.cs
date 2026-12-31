// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# has no "%g", so FmtG writes C's "%g" (6 significant digits) by hand for the values here.
using System;
using System.Globalization;
using System.Linq;

static string FmtG(double x, bool plus)
{
    string sign = double.IsNegative(x) ? "-" : (plus ? "+" : "");
    double a = Math.Abs(x);
    if (a == 0.0) return sign + "0";
    double t = a;
    int e = 0;
    while (t >= 10.0) { t /= 10.0; e++; }
    while (t < 1.0) { t *= 10.0; e--; }
    string body = a.ToString("F" + Math.Max(0, 5 - e), CultureInfo.InvariantCulture);
    if (body.Contains('.')) body = body.TrimEnd('0').TrimEnd('.');
    return sign + body;
}

static string Yn(bool b) => b ? "True" : "False";

static Complex[][] ConjugateTranspose(Complex[][] m) =>
    Enumerable.Range(0, m[0].Length).Select(i => Enumerable.Range(0, m.Length).Select(j => m[j][i].Conjugate()).ToArray()).ToArray();

static Complex[][] Mmul(Complex[][] ma, Complex[][] mb) =>
    Enumerable.Range(0, ma.Length).Select(i => Enumerable.Range(0, mb[0].Length).Select(j =>
    {
        var sum = new Complex(0, 0);
        for (int k = 0; k < mb.Length; k++) sum = sum.Plus(ma[i][k].Times(mb[k][j]));
        return sum;
    }).ToArray()).ToArray();

static Complex[][] Mi(int size) =>
    Enumerable.Range(0, size).Select(i => Enumerable.Range(0, size).Select(j => new Complex(i == j ? 1 : 0, 0)).ToArray()).ToArray();

static bool AllNearSame(Complex[] v, double eps) =>
    v.Skip(1).All(c => Math.Abs(v[0].Re - c.Re) < eps && Math.Abs(v[0].Im - c.Im) < eps);

static bool IsEqual(Complex[][][] matrices, double eps = 1e-14)
{
    if (!matrices.All(m => m.Length == matrices[0].Length)) return false;
    if (!matrices.All(m => m[0].Length == matrices[0][0].Length)) return false;
    for (int s = 0; s < matrices[0].Length; s++)
        for (int t = 0; t < matrices[0][0].Length; t++)
            if (!AllNearSame(matrices.Select(m => m[s][t]).ToArray(), eps)) return false;
    return true;
}

static bool IsHermitian(Complex[][] m, Complex[][] ct) => IsEqual(new[] { m, ct });
static bool IsNormal(Complex[][] m, Complex[][] ct) => IsEqual(new[] { Mmul(m, ct), Mmul(ct, m) });
static bool IsUnitary(Complex[][] m, Complex[][] ct)
{
    var mct = Mmul(m, ct);
    var ctm = Mmul(ct, m);
    return IsEqual(new[] { mct, ctm, Mi(mct.Length) });
}

static void Printm(string comment, Complex[][] m)
{
    Console.WriteLine(comment);
    var fields = m.Select(row => row.Select(c => FmtG(c.Re, false) + FmtG(c.Im, true) + "j").ToArray()).ToArray();
    int width = fields.SelectMany(r => r).Max(f => f.Length);
    foreach (var row in fields)
        Console.WriteLine(string.Join(", ", row.Select(f => f.PadLeft(width))));
}

double x = Math.Sqrt(2.0) / 2.0;
var matrices = new Complex[][][]
{
    new[] { new[] { new Complex(3, 0), new Complex(2, 1) },
            new[] { new Complex(2, -1), new Complex(1, 0) } },
    new[] { new[] { new Complex(1, 0), new Complex(1, 0), new Complex(0, 0) },
            new[] { new Complex(0, 0), new Complex(1, 0), new Complex(1, 0) },
            new[] { new Complex(1, 0), new Complex(0, 0), new Complex(1, 0) } },
    new[] { new[] { new Complex(x, 0), new Complex(x, 0), new Complex(0, 0) },
            new[] { new Complex(0, -x), new Complex(0, x), new Complex(0, 0) },
            new[] { new Complex(0, 0), new Complex(0, 0), new Complex(0, 1) } },
};

foreach (var matrix in matrices)
{
    Console.WriteLine();
    Printm("Matrix:", matrix);
    var ct = ConjugateTranspose(matrix);
    Printm("Its conjugate transpose:", ct);
    Console.WriteLine($"Hermitian? {Yn(IsHermitian(matrix, ct))}.");
    Console.WriteLine($"Normal?    {Yn(IsNormal(matrix, ct))}.");
    Console.WriteLine($"Unitary?   {Yn(IsUnitary(matrix, ct))}.");
}

record Complex(double Re, double Im)
{
    public Complex Conjugate() => new Complex(Re, -Im);
    public Complex Plus(Complex b) => new Complex(Re + b.Re, Im + b.Im);
    public Complex Times(Complex b) => new Complex(Re * b.Re - Im * b.Im, Re * b.Im + Im * b.Re);
}
