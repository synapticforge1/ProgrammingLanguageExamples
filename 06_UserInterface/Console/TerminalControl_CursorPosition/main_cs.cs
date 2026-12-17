// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for the shared output (D65: ANSI codes instead of Console.SetCursorPosition). See ATTRIBUTION.md.
static void Main(string[] args)
{
    Console.Write("\u001b[6;3HHello\n");
}

Main(args);
