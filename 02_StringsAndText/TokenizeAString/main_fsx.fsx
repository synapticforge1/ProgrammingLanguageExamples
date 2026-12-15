// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let str = "Hello,How,Are,You,Today"
let strings = str.Split(',')
Console.WriteLine(String.Join(".", strings))
