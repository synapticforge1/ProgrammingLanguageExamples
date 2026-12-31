// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import std::io;
import std::math;

struct Stats
{
    double sd;
    double mean;
}

ulong state = 1;

fn double next_number()
{
    state = state * 48271 % 2147483647;
    return state / 2147483647.0;
}

fn Stats sd1(double[] numbers)
{
    if (numbers.len == 0) return {};
    double sum;
    foreach (n : numbers) sum += n;
    double mean = sum / numbers.len;
    double squares;
    foreach (n : numbers) squares += (n - mean) * (n - mean);
    return { math::sqrt(squares / numbers.len), mean };
}

fn Stats sd2(double[] numbers)
{
    if (numbers.len == 0) return {};
    double sx;
    double sxx;
    double n;
    foreach (x : numbers)
    {
        sx += x;
        sxx += x * x;
        n += 1;
    }
    return { math::sqrt(n * sxx - sx * sx) / n, sx / n };
}

fn void histogram(double[] numbers)
{
    int[10] h;
    int maxwidth = 50; // characters
    foreach (n : numbers) h[(int)(n * 10)]++;
    int mx;
    foreach (i : h) mx = max(mx, i);
    io::printn();
    foreach (n, i : h)
    {
        io::printf("%.1f: ", (int)n / 10.0);
        for (int j = 0; j < i * maxwidth / mx; j++) io::print("+");
        io::printn();
    }
    io::printn();
}

fn void main()
{
    for (int size = 10; size <= 100000; size *= 10)
    {
        double[] n = mem::new_array(double, size);
        defer mem::free(n);
        foreach (&x : n) *x = next_number();
        io::printfn("\n##\n## %d numbers\n##", size);
        Stats a = sd1(n);
        io::printfn("  Naive  method: sd: %.6f, mean: %.6f", a.sd, a.mean);
        Stats b = sd2(n);
        io::printfn("  Second method: sd: %.6f, mean: %.6f", b.sd, b.mean);
        histogram(n);
    }
}
