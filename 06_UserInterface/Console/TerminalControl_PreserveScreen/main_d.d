// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

void main()
{
    write("\x1b[?1049h\x1b[H\n");
    write("Alternate buffer!\n");
    for (int i = 5; i > 0; i--)
    {
        writef("Going back in: %d\n", i);
    }
    write("\x1b[?1049l\n");
}
