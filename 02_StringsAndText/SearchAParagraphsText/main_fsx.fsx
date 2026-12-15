// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let rawText = File.ReadAllText("rsc/Traceback.txt").Replace("\r\n", "\n")
for p in rawText.Split([| "\n\n" |], StringSplitOptions.None) do
    if p.Contains "SystemError" then
        let index = p.IndexOf("Traceback (most recent call last):", StringComparison.Ordinal)
        if index <> -1 then
            printfn "%s" (p.Substring index)
            printfn "----------------"
