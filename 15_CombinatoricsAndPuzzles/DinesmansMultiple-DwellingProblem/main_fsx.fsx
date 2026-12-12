// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let names = [| "Baker"; "Cooper"; "Fletcher"; "Miller"; "Smith" |]

let rec permutations (items: int list) : int list seq =
    match items with
    | [] | [ _ ] -> Seq.singleton items
    | _ ->
        seq {
            for x in items do
                let rest = items |> List.filter (fun y -> y <> x)
                for p in permutations rest do
                    yield x :: p
        }

let solution =
    permutations [ 1; 2; 3; 4; 5 ]
    |> Seq.tryFind (fun p ->
        match p with
        | [ b; c; f; m; s ] ->
            5 <> b && 1 <> c && 1 <> f && 5 <> f && c < m && 1 < abs (s - f) && 1 < abs (c - f)
        | _ -> false)

match solution with
| Some p -> p |> List.iteri (fun i floor -> printfn "%s %d" names.[i] floor)
| None -> printfn "No solution found."
