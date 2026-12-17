// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

void main()
{
    write("\x1b[?25l\n"); // hide
    write("\x1b[?25h\n"); // show
}
