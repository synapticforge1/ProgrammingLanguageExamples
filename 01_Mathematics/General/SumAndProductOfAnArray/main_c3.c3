// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    int[4] arg = { 1, 2, 3, 4 };
    int sum = 0;
    int prod = 1;
    foreach (v : arg)
    {
        sum += v;
        prod *= v;
    }
    io::printfn("%d", sum);
    io::printfn("%d", prod);
}
