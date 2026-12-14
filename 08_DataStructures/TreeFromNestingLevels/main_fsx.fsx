// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format.
type Node =
    | Leaf of int
    | Items of Node list

// Python's to_tree: returns the index reached and the list built.
let rec toTree (x: int[]) (start: int) (depth: int) : int * Node =
    let mutable index = start
    let soFar = ResizeArray<Node>()
    let mutable fin = false
    while not fin && index < x.Length do
        let this = x.[index]
        if this = depth then
            soFar.Add(Leaf this)
            index <- index + 1
        elif this > depth then
            let (i, deeper) = toTree x index (depth + 1)
            index <- i + 1
            soFar.Add deeper
        else
            fin <- true
    // Python steps back one on a shallower value, then adds one: the caller resumes at that value.
    (index - 1, Items (List.ofSeq soFar))

let rec repr (n: Node) : string =
    match n with
    | Leaf v -> string v
    | Items xs -> "[" + String.concat ", " (List.map repr xs) + "]"

// pprint's _format with width 9
let rec format (n: Node) (indent: int) (allow: int) : string =
    let r = repr n
    match n with
    | Items xs when not xs.IsEmpty && r.Length > 9 - indent - allow ->
        let last = xs.Length - 1
        let parts = xs |> List.mapi (fun i e -> format e (indent + 1) (if i = last then allow + 1 else 1))
        "[" + String.concat (",\n" + String.replicate (indent + 1) " ") parts + "]"
    | _ -> r

let exercises : int[] list =
    [ [||]
      [| 1; 2; 4 |]
      [| 3; 1; 3; 1 |]
      [| 1; 2; 3; 1 |]
      [| 3; 2; 1; 3 |]
      [| 3; 3; 3; 1; 1; 3; 3; 3 |] ]

for flat in exercises do
    let (_, nest) = toTree flat 0 1
    let flatNode = Items [ for v in flat -> Leaf v ]
    printf "%s NESTS TO: %s\n" (repr flatNode) (repr nest)
    printf " OR %s\n\n" ((format nest 0 0).Replace("\n", "\n    "))
