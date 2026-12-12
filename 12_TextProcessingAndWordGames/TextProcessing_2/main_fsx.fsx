// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the folder's data file and output format. See ATTRIBUTION.md.
open System
open System.Collections.Generic

let file = "rsc/readings.txt"

let dates = Dictionary<string, int>()
let order = List<string>() // dates in first-seen order
let mutable count = 0
let mutable invalid = 0
let mutable ok = 0

for line in System.IO.File.ReadAllLines file do
    count <- count + 1
    match line.Split([| ' '; '\t' |], StringSplitOptions.RemoveEmptyEntries) |> List.ofArray with
    | date :: xys when xys.Length = 48 ->
        if dates.ContainsKey date then
            dates.[date] <- dates.[date] + 1
        else
            dates.[date] <- 1
            order.Add date
        let f (b, t) h = not b, (if b then int h :: t else t)
        let _, states = Seq.fold f (false, []) xys
        if Seq.forall (fun s -> s >= 1) states then
            ok <- ok + 1
    | _ -> invalid <- invalid + 1

printfn "File = %s" file
printfn ""
printfn "Duplicated dates:"
for d in order do
    if dates.[d] > 1 then
        printfn "  %s (%d times)" d dates.[d]
printfn ""
printfn "Total number of records   : %d" count
printfn "Number of invalid records : %d (%.2f%%)" invalid (float invalid / float count * 100.0)
printfn "Number which are all good : %d (%.2f%%)" ok (float ok / float count * 100.0)
