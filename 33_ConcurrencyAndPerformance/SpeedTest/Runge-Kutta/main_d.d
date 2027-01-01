// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
import core.time : MonoTime;
import std.math : sqrt;
import std.stdio : stderr, writefln;

enum END = 10.0;

double slope(double t, double y) { return t * sqrt(y); }

// The textbook form: works for any slope function and keeps every point.
double general(alias f)(int steps)
{
    double h = END / steps;
    auto ys = new double[steps + 1];
    ys[0] = 1;
    foreach (i; 0 .. steps)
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

// The same method with the slope written into the loop, and only the last point kept.
double writtenOut(double y, int steps)
{
    double h = END / steps, half = h / 2, sixth = h / 6;
    foreach (i; 0 .. steps)
    {
        double t = i * h, mid = t + half;
        double a = t * sqrt(y);
        double b = mid * sqrt(y + half * a);
        double c = mid * sqrt(y + half * b);
        double d = (t + h) * sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
double extrapolation(alias f)(int steps)
{
    double h = END / steps, y = 1;
    double[7] table;
    foreach (i; 0 .. steps)
    {
        double t = i * h, first = f(t, y);
        foreach (k; 0 .. 7)
        {
            int parts = 2 * (k + 1);
            double part = h / parts;
            double before = y, now = y + part * first;
            foreach (s; 1 .. parts)
            {
                double next = before + 2 * part * f(t + s * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            foreach_reverse (j; 0 .. k)
            {
                double ratio = cast(double) parts / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
void oneByOne(double[] ys, int steps)
{
    foreach (ref y; ys) y = writtenOut(y, steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
void sideBySide(double[] ys, int steps)
{
    double h = END / steps, half = h / 2, sixth = h / 6;
    foreach (step; 0 .. steps)
    {
        double t = step * h, mid = t + half, end = t + h;
        foreach (ref y; ys)
        {
            double a = t * sqrt(y);
            double b = mid * sqrt(y + half * a);
            double c = mid * sqrt(y + half * b);
            double d = end * sqrt(y + h * c);
            y += sixth * (a + 2 * (b + c) + d);
        }
    }
}

void reportOne(string name, int steps, double function(int) solve)
{
    auto start = MonoTime.currTime;
    double y = solve(steps);
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    int units = cast(int) ((y - 676) * 0x1p43);
    writefln("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place", name, steps, y, units);
    stderr.writefln("One start value, %s, %d steps: %.3f ms", name, steps, ms);
}

void reportMany(string name, int steps, void function(double[], int) solve)
{
    auto ys = new double[1000];
    foreach (i, ref y; ys) y = 1 + i / 100.0;
    auto start = MonoTime.currTime;
    solve(ys, steps);
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    double total = 0;
    foreach (y; ys) total += y;
    writefln("%d start values, %s, %d steps: sum of y(10) = %.6f", ys.length, name, steps, total);
    stderr.writefln("%d start values, %s, %d steps: %.3f ms", ys.length, name, steps, ms);
}

void main()
{
    reportOne("general", 1_000_000, &general!slope);
    reportOne("written out", 1_000_000, steps => writtenOut(1, steps));
    reportOne("extrapolation", 10, &extrapolation!slope);
    reportMany("one by one", 1000, &oneByOne);
    reportMany("side by side", 1000, &sideBySide);
}
