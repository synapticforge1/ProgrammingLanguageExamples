// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Transliterated from main_c.c (the Rosetta Code D solution needs an external disp library). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

void main()
{
    write("\x1b[2J\x1b[H");
}
