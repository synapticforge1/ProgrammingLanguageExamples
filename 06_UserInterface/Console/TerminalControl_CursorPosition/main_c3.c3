// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    io::print("\x1b[6;3HHello\n");
}
