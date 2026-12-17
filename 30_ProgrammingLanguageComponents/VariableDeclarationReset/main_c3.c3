// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    int[7] s = { 1, 2, 2, 3, 4, 4, 5 };

    // There is no output as 'prev' is created anew each time
    // around the loop and set explicitly to zero.
    for (int i = 0; i < 7; ++i)
    {
        int curr = s[i];
        int prev = 0;
        if (i > 0 && curr == prev) io::printfn("%d", i);
        prev = curr;
    }

    // Now 'gprev' is used and reassigned
    // each time around the loop producing the desired output.
    int gprev = 0;
    for (int i = 0; i < 7; ++i)
    {
        int curr = s[i];
        if (i > 0 && curr == gprev) io::printfn("%d", i);
        gprev = curr;
    }
}
