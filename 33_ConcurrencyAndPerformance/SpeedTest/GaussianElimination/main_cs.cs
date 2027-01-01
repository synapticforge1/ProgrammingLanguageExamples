// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
using System.Diagnostics;
using System.Globalization;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

Report("Row by row", 500, RowByRow);
Report("Fastest form", 500, EightColumns);

// Clears one column at a time.
static void RowByRow(Equations e)
{
    for (int k = 0; k < e.N; k++)
    {
        e.Pivot(k, k);
        Span<double> top = e.Row(k);
        for (int i = k + 1; i < e.N; i++)
        {
            Span<double> row = e.Row(i);
            double factor = row[k] / top[k];
            for (int j = k + 1; j < row.Length; j++) row[j] -= factor * top[j];
        }
    }
}

// Clears eight columns at a time. .NET starts a method with quick, simple code and improves it while it runs;
// AggressiveOptimization asks for the best code from the start.
[MethodImpl(MethodImplOptions.AggressiveOptimization)]
static void EightColumns(Equations e)
{
    for (int first = 0; first < e.N; first += 8)
    {
        int last = Math.Min(first + 8, e.N);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (int k = first; k < last; k++)
        {
            e.Pivot(k, first);
            Span<double> top = e.Row(k);
            for (int i = k + 1; i < e.N; i++)
            {
                Span<double> row = e.Row(i);
                row[k] /= top[k];
                Kernels.Subtract(row, top, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (int i = first + 1; i < last; i++)
            for (int k = first; k < i; k++) Kernels.Subtract(e.Row(i), e.Row(k), e.Row(i)[k], last, e.Width);
        for (int i = last; i < e.N; i++) Kernels.SubtractEight(e, i, first, last);
    }
}

static void Report(string name, int n, Action<Equations> eliminate)
{
    var e = new Equations(n);
    var watch = Stopwatch.StartNew();
    eliminate(e);
    double[] x = e.Answers();
    double ms = watch.Elapsed.TotalMilliseconds;
    double total = 0, worst = 0;
    for (int i = 0; i < n; i++)
    {
        total += x[i];
        worst = Math.Max(worst, Math.Abs(x[i] - (i % 10 + 1)));
    }
    string verdict = worst < 1e-9 ? "below" : "NOT below";
    Print(Console.Out, $"{name}, {n} equations: sum of the answers = {total:F6}, largest error {verdict} 0.000000001");
    Print(Console.Error, $"{name}, {n} equations: {ms:F3} ms");
}

static void Print(TextWriter writer, FormattableString line) => writer.WriteLine(line.ToString(CultureInfo.InvariantCulture));

// n rows of n + 1 numbers, one after another.
class Equations
{
    public readonly int N, Width;
    readonly double[] numbers;

    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    public Equations(int n)
    {
        N = n;
        Width = n + 1;
        numbers = new double[n * Width];
        long seed = 1;
        for (int i = 0; i < n; i++)
        {
            long total = 0;
            for (int j = 0; j < n; j++)
            {
                seed = seed * 48271 % 2147483647;
                long number = seed % 2001 - 1000;
                Row(i)[j] = number;
                total += number * (j % 10 + 1);
            }
            Row(i)[n] = total;
        }
    }

    public Span<double> Row(int i) => numbers.AsSpan(i * Width, Width);

    // Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public void Pivot(int k, int from)
    {
        int best = k;
        for (int i = k + 1; i < N; i++)
            if (Math.Abs(Row(i)[k]) > Math.Abs(Row(best)[k])) best = i;
        if (best == k) return;
        Span<double> a = Row(k), b = Row(best);
        for (int j = from; j < Width; j++) (a[j], b[j]) = (b[j], a[j]);
    }

    // Finds the answers from the last one to the first.
    public double[] Answers()
    {
        var x = new double[N];
        for (int i = N - 1; i >= 0; i--)
        {
            Span<double> row = Row(i);
            double rest = row[N];
            for (int j = i + 1; j < N; j++) rest -= row[j] * x[j];
            x[i] = rest / row[i];
        }
        return x;
    }
}

static class Kernels
{
    // row -= factor * top, for the columns from..to-1
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static void Subtract(Span<double> row, Span<double> top, double factor, int from, int to)
    {
        ref double r = ref MemoryMarshal.GetReference(row), t = ref MemoryMarshal.GetReference(top);
        int j = from;
        for (; j + Vector<double>.Count <= to; j += Vector<double>.Count)
            (Vector.LoadUnsafe(ref r, (nuint)j) - factor * Vector.LoadUnsafe(ref t, (nuint)j)).StoreUnsafe(ref r, (nuint)j);
        for (; j < to; j++) row[j] -= factor * top[j];
    }

    // Takes eight rows from row i, each times its factor, from column `from` on. A vector holds as many numbers as the processor
    // can work on at once.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static void SubtractEight(Equations e, int i, int first, int from)
    {
        Span<double> row = e.Row(i);
        ref double r = ref MemoryMarshal.GetReference(row);
        ref double t = ref MemoryMarshal.GetReference(e.Row(first));
        nuint w = (nuint)e.Width;
        double f0 = row[first], f1 = row[first + 1], f2 = row[first + 2], f3 = row[first + 3];
        double f4 = row[first + 4], f5 = row[first + 5], f6 = row[first + 6], f7 = row[first + 7];
        Vector<double> v0 = new(f0), v1 = new(f1), v2 = new(f2), v3 = new(f3), v4 = new(f4), v5 = new(f5), v6 = new(f6), v7 = new(f7);
        int j = from;
        for (; j + Vector<double>.Count <= e.Width; j += Vector<double>.Count)
        {
            nuint at = (nuint)j;
            Vector<double> numbers = Vector.LoadUnsafe(ref r, at);
            numbers -= v0 * Vector.LoadUnsafe(ref t, at);
            numbers -= v1 * Vector.LoadUnsafe(ref t, at + w);
            numbers -= v2 * Vector.LoadUnsafe(ref t, at + 2 * w);
            numbers -= v3 * Vector.LoadUnsafe(ref t, at + 3 * w);
            numbers -= v4 * Vector.LoadUnsafe(ref t, at + 4 * w);
            numbers -= v5 * Vector.LoadUnsafe(ref t, at + 5 * w);
            numbers -= v6 * Vector.LoadUnsafe(ref t, at + 6 * w);
            numbers -= v7 * Vector.LoadUnsafe(ref t, at + 7 * w);
            numbers.StoreUnsafe(ref r, at);
        }
        for (; j < e.Width; j++)
            for (int m = 0; m < 8; m++) row[j] -= row[first + m] * e.Row(first + m)[j];
    }
}
