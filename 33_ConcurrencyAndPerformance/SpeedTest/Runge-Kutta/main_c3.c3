// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
module runge_kutta;
import std::io, std::math, std::time::clock;

const double END = 10;

alias Slope = fn double(double t, double y);
alias SolveOne = fn double(int steps);
alias SolveMany = fn void(double[] ys, int steps);

fn double slope(double t, double y) => t * math::sqrt(y);

// The textbook form: works for any slope function and keeps every point.
fn double general(Slope f, int steps)
{
    double h = END / steps;
    double[] ys = mem::new_array(double, (sz)steps + 1);
    defer mem::free(ys);
    ys[0] = 1;
    for (int i = 0; i < steps; i++)
    {
        double t = i * h;
        double y = ys[i];
        double k1 = h * f(t, y);
        double k2 = h * f(t + h / 2, y + k1 / 2);
        double k3 = h * f(t + h / 2, y + k2 / 2);
        double k4 = h * f(t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept.
fn double written_out(double y, int steps)
{
    double h = END / steps;
    double half = h / 2;
    double sixth = h / 6;
    for (int i = 0; i < steps; i++)
    {
        double t = i * h;
        double mid = t + half;
        double a = t * math::sqrt(y);
        double b = mid * math::sqrt(y + half * a);
        double c = mid * math::sqrt(y + half * b);
        double d = (t + h) * math::sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
fn double extrapolation(Slope f, int steps)
{
    double h = END / steps;
    double y = 1;
    double[7] table;
    for (int i = 0; i < steps; i++)
    {
        double t = i * h;
        double first = f(t, y);
        for (int k = 0; k < 7; k++)
        {
            int parts = 2 * (k + 1);
            double part = h / parts;
            double before = y;
            double now = y + part * first;
            for (int s = 1; s < parts; s++)
            {
                double next = before + 2 * part * f(t + s * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            for (int j = k - 1; j >= 0; j--)
            {
                double ratio = (double)parts / (double)(2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
fn void one_by_one(double[] ys, int steps)
{
    foreach (&y : ys) *y = written_out(*y, steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
fn void side_by_side(double[] ys, int steps)
{
    double h = END / steps;
    double half = h / 2;
    double sixth = h / 6;
    for (int step = 0; step < steps; step++)
    {
        double t = step * h;
        double mid = t + half;
        double end = t + h;
        foreach (&y : ys)
        {
            double a = t * math::sqrt(*y);
            double b = mid * math::sqrt(*y + half * a);
            double c = mid * math::sqrt(*y + half * b);
            double d = end * math::sqrt(*y + h * c);
            *y += sixth * (a + 2 * (b + c) + d);
        }
    }
}

fn void report_one(String name, int steps, SolveOne solve)
{
    Clock start = clock::now();
    double y = solve(steps);
    double ms = (double)start.mark() / 1e6;
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    int units = (int)((y - 676) * 0x1p43);
    io::printfn("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place", name, steps, y, units);
    io::eprintfn("One start value, %s, %d steps: %.3f ms", name, steps, ms);
}

fn void report_many(String name, int steps, SolveMany solve)
{
    double[1000] ys;
    foreach (i, &y : ys) *y = 1 + i / 100.0;
    Clock start = clock::now();
    solve(&ys, steps);
    double ms = (double)start.mark() / 1e6;
    double total = 0;
    foreach (y : ys) total += y;
    io::printfn("%d start values, %s, %d steps: sum of y(10) = %.6f", ys.len, name, steps, total);
    io::eprintfn("%d start values, %s, %d steps: %.3f ms", ys.len, name, steps, ms);
}

fn void main()
{
    report_one("general", 1000000, fn double(int steps) => general(&slope, steps));
    report_one("written out", 1000000, fn double(int steps) => written_out(1, steps));
    report_one("extrapolation", 10, fn double(int steps) => extrapolation(&slope, steps));
    report_many("one by one", 1000, &one_by_one);
    report_many("side by side", 1000, &side_by_side);
}
