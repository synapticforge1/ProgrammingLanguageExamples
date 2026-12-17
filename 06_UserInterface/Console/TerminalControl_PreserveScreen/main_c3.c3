// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    io::print("\e[?1049h\e[H\n");
    io::print("Alternate buffer!\n");
    for (int i = 5; i > 0; i--)
    {
        io::printf("Going back in: %d\n", i);
    }
    io::print("\e[?1049l\n");
}
