// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let example (dw01Extra: string) =
    [ "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee"
      "dw01 ieee dw01 dware gtech " + dw01Extra
      "dw02 ieee dw02 dware"
      "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech"
      "dw04 dw04 ieee dw01 dware gtech"
      "dw05 dw05 ieee dware"
      "dw06 dw06 ieee dware"
      "dw07 ieee dware"
      "dware ieee dware"
      "gtech ieee gtech"
      "ramlib std ieee"
      "std_cell_lib ieee std_cell_lib"
      "synopsys" ]

// None when cyclic; otherwise the goals grouped into dependency levels, each sorted
let resolve (lines: string list) : string list list option =
    let goals =
        lines
        |> List.map (fun l -> l.Split(' ', StringSplitOptions.RemoveEmptyEntries))
        |> List.map (fun p -> p.[0], p.[1..] |> Array.filter (fun d -> d <> p.[0]) |> Set.ofArray)
        |> Map.ofList
    // a dependency that has no line of its own is a goal without dependencies
    let table =
        goals |> Map.fold (fun t _ ds -> Set.fold (fun t d -> if Map.containsKey d t then t else Map.add d Set.empty t) t ds) goals
    let rec go (finished: Set<string>) acc =
        if finished.Count = table.Count then Some (List.rev acc)
        else
            let ready =
                table
                |> Map.toList
                |> List.filter (fun (k, ds) -> not (finished.Contains k) && Set.isSubset ds finished)
                |> List.map fst
                |> List.sortWith (fun a b -> String.CompareOrdinal(a, b))
            if ready.IsEmpty then None
            else go (Set.union finished (Set.ofList ready)) (ready :: acc)
    go Set.empty []

printfn "Compile order, one dependency level per line:"
resolve (example "")
|> Option.get
|> List.iteri (fun i level -> printfn "%d: %s" (i + 1) (String.Join(" ", level)))
printfn "\nWith dw04 added to the dependencies of dw01:"
printfn "%s" (if (resolve (example "dw04")).IsSome then "orderable" else "unorderable: dependency cycle detected")
