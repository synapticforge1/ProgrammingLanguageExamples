// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
stdout.Write("\u001B[2J\u001B[H")
stdout.Flush()
