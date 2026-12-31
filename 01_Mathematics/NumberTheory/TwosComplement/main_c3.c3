// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn String bits(uint x)
{
    char[32] buf;
    for (int i = 0; i < 32; i++)
    {
        buf[i] = ((x >> (31 - i)) & 1) == 1 ? '1' : '0';
    }
    return ((String)buf[..]).tcopy();
}

fn void main()
{
    int[] values = { 0, 1, -1, 42, -42, 2147483647, int::min };
    foreach (n : values)
    {
        uint b = (uint)n;
        uint flipped = ~b;
        uint plus_one = flipped + 1;
        io::printfn("n=%d bits=%s flipped=%s plus_one=%s result=%d", n, bits(b), bits(flipped), bits(plus_one), (int)plus_one);
    }
}
