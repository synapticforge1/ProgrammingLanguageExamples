// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
using System.Diagnostics;
using System.Globalization;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

const double End = 10;

ReportOne("general", 1_000_000, steps => General(Slope, steps));
ReportOne("written out", 1_000_000, steps => WrittenOut(1, steps));
ReportOne("extrapolation", 10, steps => Extrapolation(Slope, steps));
ReportMany("one by one", 1000, OneByOne);
ReportMany("side by side", 1000, SideBySide);

static double Slope(double t, double y) => t * Math.Sqrt(y);

// The textbook form: works for any slope function and keeps every point.
static double General(Func<double, double, double> f, int steps)
{
    double h = End / steps;
    var ys = new double[steps + 1];
    ys[0] = 1;
    for (int i = 0; i < steps; i++)
    {
        double t = i * h, y = ys[i];
        double k1 = h * f(t, y);
        double k2 = h * f(t + h / 2, y + k1 / 2);
        double k3 = h * f(t + h / 2, y + k2 / 2);
        double k4 = h * f(t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept. .NET starts a method
// with quick, simple code and improves it while it runs; AggressiveOptimization asks for the best code from the start.
[MethodImpl(MethodImplOptions.AggressiveOptimization)]
static double WrittenOut(double y, int steps)
{
    double h = End / steps, half = h / 2, sixth = h / 6;
    for (int i = 0; i < steps; i++)
    {
        double t = i * h, mid = t + half;
        double a = t * Math.Sqrt(y);
        double b = mid * Math.Sqrt(y + half * a);
        double c = mid * Math.Sqrt(y + half * b);
        double d = (t + h) * Math.Sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
static double Extrapolation(Func<double, double, double> f, int steps)
{
    double h = End / steps, y = 1;
    var table = new double[7];
    for (int i = 0; i < steps; i++)
    {
        double t = i * h, first = f(t, y);
        for (int k = 0; k < table.Length; k++)
        {
            int parts = 2 * (k + 1);
            double part = h / parts;
            double before = y, now = y + part * first;
            for (int s = 1; s < parts; s++)
            {
                (before, now) = (now, before + 2 * part * f(t + s * part, now));
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            for (int j = k - 1; j >= 0; j--)
            {
                double ratio = (double)parts / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
static void OneByOne(double[] ys, int steps)
{
    for (int i = 0; i < ys.Length; i++) ys[i] = WrittenOut(ys[i], steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so a vector holds
// as many of them as the processor can work on at once.
[MethodImpl(MethodImplOptions.AggressiveOptimization)]
static void SideBySide(double[] ys, int steps)
{
    double h = End / steps, half = h / 2, sixth = h / 6;
    Span<Vector<double>> vectors = MemoryMarshal.Cast<double, Vector<double>>(ys.AsSpan());
    Span<double> rest = ys.AsSpan(vectors.Length * Vector<double>.Count);
    for (int step = 0; step < steps; step++)
    {
        double t = step * h, mid = t + half, end = t + h;
        foreach (ref Vector<double> y in vectors)
        {
            Vector<double> a = t * Vector.SquareRoot(y);
            Vector<double> b = mid * Vector.SquareRoot(y + half * a);
            Vector<double> c = mid * Vector.SquareRoot(y + half * b);
            Vector<double> d = end * Vector.SquareRoot(y + h * c);
            y += sixth * (a + 2 * (b + c) + d);
        }
        foreach (ref double y in rest)
        {
            double a = t * Math.Sqrt(y);
            double b = mid * Math.Sqrt(y + half * a);
            double c = mid * Math.Sqrt(y + half * b);
            double d = end * Math.Sqrt(y + h * c);
            y += sixth * (a + 2 * (b + c) + d);
        }
    }
}

static void ReportOne(string name, int steps, Func<int, double> solve)
{
    var watch = Stopwatch.StartNew();
    double y = solve(steps);
    double ms = watch.Elapsed.TotalMilliseconds;
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    int units = (int)((y - 676) * (1L << 43));
    Print(Console.Out, $"One start value, {name}, {steps} steps: y(10) = {y:F6}, off by {units} units in the last place");
    Print(Console.Error, $"One start value, {name}, {steps} steps: {ms:F3} ms");
}

static void ReportMany(string name, int steps, Action<double[], int> solve)
{
    var ys = new double[1000];
    for (int i = 0; i < ys.Length; i++) ys[i] = 1 + i / 100.0;
    var watch = Stopwatch.StartNew();
    solve(ys, steps);
    double ms = watch.Elapsed.TotalMilliseconds;
    double total = 0;
    foreach (double y in ys) total += y;
    Print(Console.Out, $"{ys.Length} start values, {name}, {steps} steps: sum of y(10) = {total:F6}");
    Print(Console.Error, $"{ys.Length} start values, {name}, {steps} steps: {ms:F3} ms");
}

static void Print(TextWriter writer, FormattableString line) => writer.WriteLine(line.ToString(CultureInfo.InvariantCulture));
