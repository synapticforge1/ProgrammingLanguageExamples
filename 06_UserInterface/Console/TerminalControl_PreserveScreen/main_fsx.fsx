// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
stdout.Write("\u001B[?1049h\u001B[H\n")
stdout.Write("Alternate buffer!\n")

for i in 5 .. -1 .. 1 do
    stdout.Write("Going back in: " + string i + "\n")

stdout.Write("\u001B[?1049l\n")
stdout.Flush()
