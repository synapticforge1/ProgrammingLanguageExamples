// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int squared_sum(int[] l)
{
    int sum = 0;
    foreach (x : l) sum += x * x;
    return sum;
}

fn void main()
{
    int[5] list = { 1, 2, 3, 4, 5 };
    int[] empty = {};
    io::printfn("%d", squared_sum(&list));
    io::printfn("%d", squared_sum(&list));
    io::printfn("%d", squared_sum(&list));
    io::printfn("%d", squared_sum(empty));
}
