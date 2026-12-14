// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) list of child nodes; indent form: an ordered list of (depth, name)
type Node = { Name: string; Children: Node list }

let node name kids = { Name = name; Children = kids }

let rec toIndent (n: Node) (depth: int) : (int * string) list =
    (depth, n.Name) :: (n.Children |> List.collect (fun c -> toIndent c (depth + 1)))

// Takes the items at this depth from the front of the list; returns the nodes built and the items left over.
let rec toNest (flat: (int * string) list) (depth: int) : Node list * (int * string) list =
    match flat with
    | (d, name) :: rest when d = depth ->
        let kids, rest1 = toNest rest (depth + 1)
        let siblings, rest2 = toNest rest1 depth
        node name kids :: siblings, rest2
    | _ -> [], flat

// Python repr of a nest node: ('name', [child, ...])
let rec repr (n: Node) : string = "('" + n.Name + "', " + reprList n.Children + ")"
and reprList (kids: Node list) : string = "[" + String.concat ", " (kids |> List.map repr) + "]"

// pprint with width 25: break what does not fit
let rec pp (n: Node) (indent: int) (allow: int) : string =
    let r = repr n
    if r.Length <= 25 - indent - allow then r
    else "('" + n.Name + "',\n" + String.replicate (indent + 1) " " + ppList n.Children (indent + 1) (allow + 1) + ")"
and ppList (kids: Node list) (indent: int) (allow: int) : string =
    let r = reprList kids
    if r.Length <= 25 - indent - allow then r
    else
        let n = List.length kids
        let parts = kids |> List.mapi (fun i k -> pp k (indent + 1) (if i = n - 1 then allow + 1 else 1))
        "[" + String.concat (",\n" + String.replicate (indent + 1) " ") parts + "]"

let ppIndent (flat: (int * string) list) : string =
    let items = flat |> List.map (fun (d, name) -> sprintf "(%d, '%s')" d name)
    let one = "[" + String.concat ", " items + "]"
    if one.Length <= 25 then one else "[" + String.concat ",\n " items + "]"

printfn "Start Nest format:"
let nest =
    node "RosettaCode" [
        node "rocks" [ node "code" []; node "comparison" []; node "wiki" [] ]
        node "mocks" [ node "trolling" [] ] ]
printfn "%s" (pp nest 0 0)

printfn "\n... To Indent format:"
let asInd = toIndent nest 0
printfn "%s" (ppIndent asInd)

printfn "\n... To Nest format:"
let kids, _ = toNest (List.tail asInd) 1
let asNest = node (snd (List.head asInd)) kids
printfn "%s" (pp asNest 0 0)

if nest <> asNest then printfn "Whoops round-trip issues"
