// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int f(int n, int x, int y)
{
    if (n == 0)
    {
        return x + y;
    }
    else if (y == 0)
    {
        return x;
    }
    return f(n - 1, f(n, x, y - 1), f(n, x, y - 1) + y);
}

fn void main()
{
    io::printfn("F(1,3,3) =  %d", f(1, 3, 3));
}
