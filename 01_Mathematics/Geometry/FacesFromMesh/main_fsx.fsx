// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let rotationEqual (a: int[]) (b: int[]) =
    let n = a.Length
    seq { 0 .. n - 1 } |> Seq.exists (fun r -> seq { 0 .. n - 1 } |> Seq.forall (fun i -> a.[(r + i) % n] = b.[i]))

// Checks if two perimeters are equal by rotation or reflection.
let perimEqual (p1: int[]) (p2: int[]) =
    if p1.Length <> p2.Length then false
    elif Set.ofArray p1 <> Set.ofArray p2 then false
    elif rotationEqual p1 p2 then true
    else rotationEqual p1 (Array.rev p2)

let sortedEdges (e: (int * int) list) = List.sort e

// Converts a collection of edges into an ordered perimeter sequence; None when the format is invalid.
let edgeToPeriphery (e: (int * int) list) : int list option =
    let edges = ResizeArray(sortedEdges e)
    if edges.Count = 0 then
        Some []
    else
        let (a0, b0) = edges.[0]
        edges.RemoveAt 0
        let p = ResizeArray [ a0; b0 ]
        let mutable last = b0
        let mutable failed = false
        while not failed && edges.Count > 0 do
            let l = last
            let idx = edges.FindIndex(fun (i, j) -> i = l || j = l)
            if idx < 0 then
                failed <- true
            else
                let (i, j) = edges.[idx]
                let nxt = if i = l then j else i
                p.Add nxt
                last <- nxt
                edges.RemoveAt idx
        if failed then
            None
        else
            p.RemoveAt(p.Count - 1)
            Some(List.ofSeq p)

Console.WriteLine "Perimeter format equality checks:"
for (n1, p1, n2, p2) in
    [ ("Q", [| 8; 1; 3 |], "R", [| 1; 3; 8 |])
      ("U", [| 18; 8; 14; 10; 12; 17; 19 |], "V", [| 8; 14; 10; 12; 17; 19; 18 |]) ] do
    Console.WriteLine(sprintf "  %s %s %s" n1 (if perimEqual p1 p2 then "==" else "!=") n2)

Console.WriteLine "\nEdge to perimeter format translations:"
let edgeD =
    [ ("E", [ (1, 11); (7, 11); (1, 7) ])
      ("F", [ (11, 23); (1, 17); (17, 23); (1, 11) ])
      ("G", [ (8, 14); (17, 19); (10, 12); (10, 14); (12, 17); (8, 18); (18, 19) ])
      ("H", [ (1, 3); (9, 11); (3, 11); (1, 11) ]) ]
for (name, edges) in edgeD do
    let shown = sortedEdges edges |> List.map (fun (a, b) -> sprintf "(%d, %d)" a b) |> String.concat ", "
    let text =
        match edgeToPeriphery edges with
        | Some p -> "[" + (p |> List.map string |> String.concat ", ") + "]"
        | None -> ">>>Error! Invalid edge format<<<"
    Console.WriteLine(sprintf "  %s: {%s}\n     -> %s" name shown text)
