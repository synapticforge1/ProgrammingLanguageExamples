// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output (final byte H and a newline, as in main_py.py). See ATTRIBUTION.md.
import std.stdio;

void main()
{
  writef("\033[6;3HHello\n");
}
