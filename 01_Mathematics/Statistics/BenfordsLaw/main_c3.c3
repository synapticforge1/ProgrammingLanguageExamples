// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;
import std::math::bigint;

const int COUNT = 1000;

fn BigInt[] generate_fibonacci(int n)
{
    BigInt[] fib = mem::talloc_array(BigInt, n);
    fib[0] = bigint::from_int(1);
    fib[1] = bigint::from_int(1);
    for (int i = 2; i < n; i++) fib[i] = fib[i - 2].add(fib[i - 1]);
    return fib;
}

fn void main() => @pool()
{
    BigInt[] numbers = generate_fibonacci(COUNT);

    int[10] first_digits;
    foreach (&number : numbers)
    {
        String text = number.to_string(tmem);
        first_digits[text[0] - '0']++;
    }

    io::printfn("%-12s%-12s%-12s", "digit", "actual", "expected");
    for (int i = 1; i < 10; i++)
    {
        double actual = (double)first_digits[i] / numbers.len;
        double expected = math::log10(1 + 1.0 / i);
        io::printfn("%-12d%-12.6f%-12.6f", i, actual, expected);
    }
}
