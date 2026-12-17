// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md. C3 has no nested functions; the helper is a module-private function.
import std::io;

fn long fib_i(long n) @private
{
    return n < 2 ? n : fib_i(n - 2) + fib_i(n - 1);
}

fn void main()
{
    long[8] ns = { -1, 0, 1, 2, 3, 4, 5, 10 };
    foreach (n : ns)
    {
        if (n < 0)
        {
            io::printfn("Fib(%d) = None", n);
        }
        else
        {
            io::printfn("Fib(%d) = %d", n, fib_i(n));
        }
    }
}
