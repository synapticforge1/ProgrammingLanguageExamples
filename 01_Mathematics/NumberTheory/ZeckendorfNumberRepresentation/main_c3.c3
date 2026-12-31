// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Zr
{
    int remaining;
    ulong set;
}

fn void main()
{
    io::print("Fibonacci digit multipliers: [");
    print_multipliers(1, 1, 20);
    io::printn("]");
    for (int i = 0; i <= 20; i++)
    {
        io::printfn("%3d: %8b", i, zeckendorf(i));
    }
}

// Prints the sequence {1, 2, 3,..} from its first member >= n down to 1:
// construct sequence on the way in, print it on the way out.
fn void print_multipliers(int fib0, int fib1, int n)
{
    if (fib1 < n)
    {
        print_multipliers(fib1, fib0 + fib1, n);
        io::print(", ");
    }
    io::print(fib1);
}

fn ulong zeckendorf(int n)
{
    // initial arguments of fib0 = 1 and fib1 = 1 will produce
    // the Fibonacci sequence {1, 2, 3,..} on the stack as successive
    // values of fib1.
    return zr(1, 1, n, 0).set;
}

fn Zr zr(int fib0, int fib1, int n, uint bit)
{
    if (fib1 > n)
    {
        return { n, 0 };
    }
    // recurse.
    // construct sequence on the way in, construct ZR on the way out.
    Zr r = zr(fib1, fib0 + fib1, n, bit + 1);
    if (fib1 <= r.remaining)
    {
        r.set |= 1UL << bit;
        r.remaining -= fib1;
    }
    return r;
}
