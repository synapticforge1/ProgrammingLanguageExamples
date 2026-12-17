// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for D65: ANSI codes instead of Console.CursorVisible, no sleeps. See ATTRIBUTION.md.
System.Console.Write("\u001B[?25l\n"); // hide the cursor
System.Console.Write("\u001B[?25h\n"); // show it again
