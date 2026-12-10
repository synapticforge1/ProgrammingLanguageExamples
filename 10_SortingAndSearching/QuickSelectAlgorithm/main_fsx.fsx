// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for an F# script and the shared output format. See ATTRIBUTION.md.
let rec quickselect k list = 
    match list with
    | [] -> failwith "Cannot take largest element of empty list."
    | [a] -> a
    | x::xs ->
        let (ys, zs) = List.partition (fun arg -> arg < x) xs
        let l = List.length ys
        if k < l then quickselect k ys
        elif k > l then quickselect (k-l-1) zs
        else x
//end quickselect

let v = [9; 8; 7; 6; 5; 0; 1; 2; 3; 4]
let result = [for i in 0..(List.length v - 1) -> string (quickselect i v)]
printfn "[%s]" (String.concat ", " result)
