// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Element = { Name: string; Population: float }

let list =
    [| { Name = "Lagos"; Population = 21.0 }
       { Name = "Cairo"; Population = 15.2 }
       { Name = "Kinshasa-Brazzaville"; Population = 11.3 }
       { Name = "Greater Johannesburg"; Population = 7.55 }
       { Name = "Mogadishu"; Population = 5.85 }
       { Name = "Khartoum-Omdurman"; Population = 4.98 }
       { Name = "Dar Es Salaam"; Population = 4.7 }
       { Name = "Alexandria"; Population = 4.58 }
       { Name = "Abidjan"; Population = 4.4 }
       { Name = "Casablanca"; Population = 3.98 } |]

let find (cond: Element -> bool) : int =
    match Array.tryFindIndex cond list with
    | Some i -> i
    | None -> -1

printfn "%d" (find (fun e -> e.Name = "Dar Es Salaam"))

let i = find (fun e -> e.Population < 5.0)
if i < 0 then printfn "*** not found ***" else printfn "%s" list.[i].Name

let j = find (fun e -> e.Name.StartsWith("A"))
if j < 0 then printfn "*** not found ***" else printfn "%g" list.[j].Population
