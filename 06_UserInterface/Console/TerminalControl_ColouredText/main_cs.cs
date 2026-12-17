// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Adapted from the Rosetta Code C# solution (GFDL 1.3), which sets Console.ForegroundColor and BackgroundColor (D65: ANSI codes instead of Console colours). See ATTRIBUTION.md.
// NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
using System;

const string Reset = "\u001b[0m";
var o = Console.Out;
o.Write("\u001b[31m" + "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" + Reset + "\n");
o.Write("\u001b[44m\u001b[33m" + "What a cute console!" + Reset + "\n");
o.Write("This is an \u001b[1mimportant\u001b[22m word" + Reset + "\n");
o.Write("\u001b[33m" + "Rosetta Code!" + Reset + "\n");
o.Write("\u001b[36m" + "Rosetta Code!" + Reset + "\n");
o.Write("\u001b[32m" + "Rosetta Code!" + Reset + "\n");
o.Write("\u001b[35m" + "Rosetta Code!" + Reset + "\n");
o.Write("\u001b[43m\u001b[34m\u001b[1m" + new string(' ', 40) + " == Good Bye!" + Reset + "\n");
o.Flush();
