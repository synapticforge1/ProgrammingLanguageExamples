// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
// The shared data mixes integers and strings, so the elements are boxed objects; List.distinct keeps the first occurrences in order.
let items : obj list = [box 1; box 2; box 3; box "a"; box "b"; box "c"; box 2; box 3; box 4; box "b"; box "c"; box "d"]

let show (x : obj) =
    match x with
    | :? string as s -> "'" + s + "'"
    | _ -> string x

printfn "[%s]" (items |> List.distinct |> List.map show |> String.concat ", ")
