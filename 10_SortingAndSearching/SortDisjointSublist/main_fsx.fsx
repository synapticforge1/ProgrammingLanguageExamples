// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

let sortSublist (data: int[]) (indices: int list) =
    let sortedIdx = indices |> List.sort
    let sortedVals = indices |> List.map (fun i -> data.[i]) |> List.sort
    List.iter2 (fun i v -> data.[i] <- v) sortedIdx sortedVals

let values = [| 7; 6; 5; 4; 3; 2; 1; 0 |]
sortSublist values [ 6; 1; 7 ]
printfn "[%s]" (String.concat ", " (values |> Array.map string))
