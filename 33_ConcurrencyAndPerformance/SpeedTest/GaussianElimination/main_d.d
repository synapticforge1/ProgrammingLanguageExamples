// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
import core.time : MonoTime;
import ldc.attributes : restrict;
import std.algorithm : max, min, swapRanges;
import std.math : abs;
import std.stdio : stderr, writefln;

// n rows of n + 1 numbers, one after another.
struct Equations
{
    int n, width;
    double[] numbers;

    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    this(int n)
    {
        this.n = n;
        width = n + 1;
        numbers = new double[n * width];
        long seed = 1;
        foreach (i; 0 .. n)
        {
            long total = 0;
            foreach (j; 0 .. n)
            {
                seed = seed * 48271 % 2147483647;
                long number = seed % 2001 - 1000;
                row(i)[j] = number;
                total += number * (j % 10 + 1);
            }
            row(i)[n] = total;
        }
    }

    double[] row(int i) { return numbers[i * width .. (i + 1) * width]; }

    // Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    void pivot(int k, int from)
    {
        int best = k;
        foreach (i; k + 1 .. n)
            if (abs(row(i)[k]) > abs(row(best)[k])) best = i;
        if (best != k) swapRanges(row(k)[from .. $], row(best)[from .. $]);
    }

    // Finds the answers from the last one to the first.
    double[] answers()
    {
        auto x = new double[n];
        foreach_reverse (i; 0 .. n)
        {
            double rest = row(i)[n];
            foreach (j; i + 1 .. n) rest -= row(i)[j] * x[j];
            x[i] = rest / row(i)[i];
        }
        return x;
    }
}

// row -= factor * top, for the columns from..to-1
void subtract(@restrict double* row, @restrict const(double)* top, double factor, int from, int to)
{
    foreach (j; from .. to) row[j] -= factor * top[j];
}

// Clears one column at a time.
void rowByRow(ref Equations e)
{
    foreach (k; 0 .. e.n)
    {
        e.pivot(k, k);
        double[] top = e.row(k);
        foreach (i; k + 1 .. e.n) subtract(e.row(i).ptr, top.ptr, e.row(i)[k] / top[k], k + 1, e.width);
    }
}

// row -= the sum of eight factors, each times its own row. The eight rows lie one after another.
void subtractEight(@restrict double* row, @restrict const(double)* top, double[8] f, int width, int from)
{
    foreach (j; from .. width)
    {
        double number = row[j];
        static foreach (m; 0 .. 8) number -= f[m] * top[m * width + j];
        row[j] = number;
    }
}

// Clears eight columns at a time.
void eightColumns(ref Equations e)
{
    for (int first = 0; first < e.n; first += 8)
    {
        int last = min(first + 8, e.n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        foreach (k; first .. last)
        {
            e.pivot(k, first);
            double[] top = e.row(k);
            foreach (i; k + 1 .. e.n)
            {
                double[] row = e.row(i);
                row[k] /= top[k];
                subtract(row.ptr, top.ptr, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        foreach (i; first + 1 .. last)
            foreach (k; first .. i) subtract(e.row(i).ptr, e.row(k).ptr, e.row(i)[k], last, e.width);
        foreach (i; last .. e.n)
        {
            double[8] factors = e.row(i)[first .. first + 8];
            subtractEight(e.row(i).ptr, e.row(first).ptr, factors, e.width, last);
        }
    }
}

void report(string name, int n, void function(ref Equations) eliminate)
{
    auto e = Equations(n);
    auto start = MonoTime.currTime;
    eliminate(e);
    double[] x = e.answers();
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    double total = 0, worst = 0;
    foreach (i, answer; x)
    {
        total += answer;
        worst = max(worst, abs(answer - (i % 10 + 1)));
    }
    writefln("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001", name, n, total,
        worst < 1e-9 ? "below" : "NOT below");
    stderr.writefln("%s, %d equations: %.3f ms", name, n, ms);
}

void main()
{
    report("Row by row", 500, &rowByRow);
    report("Fastest form", 500, &eightColumns);
}
