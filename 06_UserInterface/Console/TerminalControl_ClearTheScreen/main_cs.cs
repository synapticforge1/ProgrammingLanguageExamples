// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code C# solution (GFDL 1.3) (D65: writes ANSI codes instead of calling Console.Clear()). See ATTRIBUTION.md.
System.Console.Out.Write("\u001B[2J\u001B[H");
System.Console.Out.Flush();
