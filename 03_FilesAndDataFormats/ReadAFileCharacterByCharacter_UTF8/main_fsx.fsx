// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)
try
    let text = File.ReadAllText("rsc/input.txt", Encoding.UTF8)
    // One Unicode code point (Rune) at a time, so a surrogate pair is not split.
    for r in text.EnumerateRunes() do
        Console.Write(r.ToString() + "\n")
with :? IOException as e ->
    Console.Write("An error occurred: " + e.Message + "\n")
