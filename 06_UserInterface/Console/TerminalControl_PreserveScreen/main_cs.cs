// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var o = System.Console.Out;
o.Write("\u001B[?1049h\u001B[H\n");
o.Write("Alternate buffer!\n");

for (int i = 5; i > 0; i--)
{
    o.Write("Going back in: " + i + "\n");
}

o.Write("\u001B[?1049l\n");
o.Flush();
