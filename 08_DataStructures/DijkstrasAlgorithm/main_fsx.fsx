// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Directed graph from the task: (start, end, cost)
let edges =
    [ ("a", "b", 7); ("a", "c", 9); ("a", "f", 14)
      ("b", "c", 10); ("b", "d", 15); ("c", "d", 11)
      ("c", "f", 2); ("d", "e", 6); ("e", "f", 9) ]

let dijkstra (edges: (string * string * int) list) (source: string) (dest: string) : string list =
    let vertices =
        edges |> List.collect (fun (s, e, _) -> [ s; e ]) |> List.distinct
    let dist = System.Collections.Generic.Dictionary<string, int>()
    let previous = System.Collections.Generic.Dictionary<string, string option>()
    for v in vertices do
        dist.[v] <- System.Int32.MaxValue
        previous.[v] <- None
    dist.[source] <- 0
    let q = System.Collections.Generic.HashSet<string>(vertices)
    let mutable stop = false
    while q.Count > 0 && not stop do
        // vertex of q with the smallest distance
        let u = q |> Seq.minBy (fun v -> dist.[v])
        q.Remove u |> ignore
        if dist.[u] = System.Int32.MaxValue || u = dest then
            stop <- true
        else
            for (s, e, cost) in edges do
                if s = u then
                    let alt = dist.[u] + cost
                    if alt < dist.[e] then
                        dist.[e] <- alt
                        previous.[e] <- Some u
    let rec build v acc =
        match previous.[v] with
        | Some p -> build p (v :: acc)
        | None -> v :: acc
    build dest []

let path = dijkstra edges "a" "e"
printfn "[%s]" (path |> List.map (fun v -> "'" + v + "'") |> String.concat ", ")
