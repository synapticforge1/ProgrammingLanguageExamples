// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module sum_of_a_series;
import std::io;

fn double invsqr(double n)
{
    return 1 / (n * n);
}

fn void main()
{
    int start = 1;
    int end = 1000;
    double sum = 0.0;
    for (int i = start; i <= end; i++)
    {
        sum += invsqr((double)i);
    }
    io::printfn("%.14f", sum);
}
