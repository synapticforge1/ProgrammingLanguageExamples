// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

char[3] a1 = { 'a', 'b', 'c' };
char[3] a2 = { 'A', 'B', 'C' };
int[3] a3 = { 1, 2, 3 };

fn void main()
{
    for (int i = 0; i < 3; i++)
    {
        io::printfn("%c%c%d", a1[i], a2[i], a3[i]);
    }
}
