// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
let words = System.IO.File.ReadAllLines "rsc/unixdict.txt" |> Array.filter (fun w -> w <> "")
let xss = Seq.groupBy (Array.ofSeq >> Array.sort) words |> Seq.toArray
let m = Seq.map (snd >> Seq.length) xss |> Seq.max
for (_, ws) in xss do
    if Seq.length ws = m then
        printfn "[%s]" (ws |> Seq.map (fun w -> "'" + w + "'") |> String.concat ", ")
