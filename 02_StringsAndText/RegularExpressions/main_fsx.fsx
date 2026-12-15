// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text.RegularExpressions

let str = "This is a string"

if Regex("string$").IsMatch(str) then
    printfn "Ends with string."

let result = Regex(" a ").Replace(str, " another ")
printfn "%s" result
