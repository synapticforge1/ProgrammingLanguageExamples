// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn long sum_digits(long num, long base)
{
    long n = num < 0 ? -num : num;
    long sum = 0;
    while (n >= base)
    {
        sum += n % base;
        n /= base;
    }
    return sum + n;
}

fn void main()
{
    io::printfn("%d", sum_digits(1, 10));
    io::printfn("%d", sum_digits(12345, 10));
    io::printfn("%d", sum_digits(-123045, 10));
    io::printfn("%d", sum_digits(0xfe, 16));
    io::printfn("%d", sum_digits(0xf0e, 16));
}
