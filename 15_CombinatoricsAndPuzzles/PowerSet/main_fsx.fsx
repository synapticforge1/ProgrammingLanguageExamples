// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared subset order and output. See ATTRIBUTION.md.
// The RC fold over the elements is kept; each element's new subsets are appended after the old ones.
let show (s: int list) = "[" + String.concat ", " (List.map string s) + "]"
let showSets (ss: int list list) = "[" + String.concat ", " (List.map show ss) + "]"

let powerSet xs =
    List.fold (fun r e ->
        printfn "r: %-55s e: %d" (showSets r) e
        r @ List.map (fun s -> s @ [e]) r) [[]] xs

let s = [0; 1; 2; 3]
let ps = powerSet s
printfn "\npowersetlist(%s) =\n  %s" (show s) (showSets ps)
