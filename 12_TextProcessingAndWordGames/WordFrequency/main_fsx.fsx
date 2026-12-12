// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format (words are runs of letters, digits and '_'; the page's Latin-only regex missed them). See ATTRIBUTION.md.
open System.IO
open System.Text.RegularExpressions
let g=Regex(@"[\p{L}\p{N}_]+").Matches(File.ReadAllText "rsc/les_mis_135-0.txt")
printfn "%10s %6s" "WORD" "COUNT"
// countBy keeps first-seen order and sortBy is stable, so ties keep first-seen order
[for n in g do yield n.Value.ToLowerInvariant()]|>List.countBy(id)|>List.sortBy(fun n->(-(snd n)))|>List.take 10|>List.iter(fun (w,c)->printfn "%10s %6d" w c)
