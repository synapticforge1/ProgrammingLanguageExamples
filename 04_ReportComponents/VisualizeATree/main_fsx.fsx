// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Tree =
    | Leaf of int
    | Node of Tree list

let rec flat t =
    match t with
    | Leaf v -> string v
    | Node kids -> "(" + String.concat ", " (List.map flat kids) + ")"

// A tuple prints "(", its elements one per line at one column further in, and ")".
let rec print indent t =
    match t with
    | Leaf v -> printf "%d" v
    | Node kids ->
        printf "("
        kids |> List.iteri (fun c k ->
            if c > 0 then printf ",\n%s" (String.replicate (indent + 1) " ")
            print (indent + 1) k)
        printf ")"

let l v = Leaf v
let trees =
    [ Node [ l 1; l 2; l 3; l 4; l 5; l 6; l 7; l 8 ]
      Node [ l 1; Node [ Node [ l 2; l 3 ]; Node [ l 4; Node [ l 5; Node [ Node [ l 6; l 7 ]; l 8 ] ] ] ] ]
      Node [ Node [ Node [ Node [ l 1; l 2 ]; l 3 ]; l 4 ]; l 5; l 6; l 7; l 8 ] ]

for tree in trees do
    printfn "\nTree %s can be pprint'd as:" (flat tree)
    print 0 tree
    printfn ""
