// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
module gaussian;
import std::io, std::math, std::time::clock;

alias Eliminate = fn void(Equations* e);

// n rows of n + 1 numbers, one after another.
struct Equations
{
    int n;
    int width;
    double[] numbers;
}

// Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
fn void Equations.init(&self, int n)
{
    *self = { .n = n, .width = n + 1, .numbers = mem::new_array(double, (sz)n * n + n) };
    long seed = 1;
    for (int i = 0; i < n; i++)
    {
        double* row = self.row(i);
        long total = 0;
        for (int j = 0; j < n; j++)
        {
            seed = seed * 48271 % 2147483647;
            long number = seed % 2001 - 1000;
            row[j] = (double)number;
            total += number * (long)(j % 10 + 1);
        }
        row[n] = (double)total;
    }
}

fn double* Equations.row(&self, int i) @inline => self.numbers.ptr + (sz)i * self.width;

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
fn void Equations.pivot(&self, int k, int from)
{
    int best = k;
    for (int i = k + 1; i < self.n; i++)
    {
        if (math::abs(self.row(i)[k]) > math::abs(self.row(best)[k])) best = i;
    }
    if (best == k) return;
    double* a = self.row(k);
    double* b = self.row(best);
    for (int j = from; j < self.width; j++)
    {
        double t = a[j];
        a[j] = b[j];
        b[j] = t;
    }
}

// Finds the answers from the last one to the first.
fn void Equations.answers(&self, double[] x)
{
    for (int i = self.n - 1; i >= 0; i--)
    {
        double* row = self.row(i);
        double rest = row[self.n];
        for (int j = i + 1; j < self.n; j++) rest -= row[j] * x[j];
        x[i] = rest / row[i];
    }
}

// row -= factor * top, for the columns from..to-1
fn void subtract(double* row, double* top, double factor, int from, int to)
{
    for (int j = from; j < to; j++) row[j] -= factor * top[j];
}

// Clears one column at a time.
fn void row_by_row(Equations* e)
{
    for (int k = 0; k < e.n; k++)
    {
        e.pivot(k, k);
        double* top = e.row(k);
        for (int i = k + 1; i < e.n; i++)
        {
            double* row = e.row(i);
            subtract(row, top, row[k] / top[k], k + 1, e.width);
        }
    }
}

// row -= the sum of eight factors, each times its own row. The eight rows lie one after another.
fn void subtract_eight(double* row, double* top, double* factors, int width, int from)
{
    double[8] f = *(double[8]*)factors;
    for (int j = from; j < width; j++)
    {
        double number = row[j];
        $for int $m = 0; $m < 8; $m++:
            number -= f[$m] * top[$m * width + j];
        $endfor
        row[j] = number;
    }
}

// Clears eight columns at a time.
fn void eight_columns(Equations* e)
{
    int w = e.width;
    for (int first = 0; first < e.n; first += 8)
    {
        int last = min(first + 8, e.n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (int k = first; k < last; k++)
        {
            e.pivot(k, first);
            double* top = e.row(k);
            for (int i = k + 1; i < e.n; i++)
            {
                double* row = e.row(i);
                row[k] /= top[k];
                subtract(row, top, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (int i = first + 1; i < last; i++)
        {
            for (int k = first; k < i; k++) subtract(e.row(i), e.row(k), e.row(i)[k], last, w);
        }
        for (int i = last; i < e.n; i++) subtract_eight(e.row(i), e.row(first), e.row(i) + first, w, last);
    }
}

fn void report(String name, int n, Eliminate eliminate)
{
    Equations e;
    e.init(n);
    defer mem::free(e.numbers);
    double[] x = mem::new_array(double, n);
    defer mem::free(x);
    Clock start = clock::now();
    eliminate(&e);
    e.answers(x);
    double ms = (double)start.mark() / 1e6;
    double total;
    double worst;
    foreach (int i, answer : x)
    {
        total += answer;
        worst = max(worst, math::abs(answer - (double)(i % 10 + 1)));
    }
    io::printfn("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001", name, n, total,
        worst < 1e-9 ? "below" : "NOT below");
    io::eprintfn("%s, %d equations: %.3f ms", name, n, ms);
}

fn void main()
{
    report("Row by row", 500, &row_by_row);
    report("Fastest form", 500, &eight_columns);
}
