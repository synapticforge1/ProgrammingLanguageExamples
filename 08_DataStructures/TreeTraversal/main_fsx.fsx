// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Tree =
    | Empty
    | Node of value: int * left: Tree * right: Tree

let leaf v = Node(v, Empty, Empty)

let rec preorder t =
    match t with
    | Empty -> []
    | Node(v, l, r) -> [ v ] @ preorder l @ preorder r

let rec inorder t =
    match t with
    | Empty -> []
    | Node(v, l, r) -> inorder l @ [ v ] @ inorder r

let rec postorder t =
    match t with
    | Empty -> []
    | Node(v, l, r) -> postorder l @ postorder r @ [ v ]

// right, left, node
let rec reversePreorder t =
    match t with
    | Empty -> []
    | Node(v, l, r) -> reversePreorder r @ reversePreorder l @ [ v ]

let levelorder t =
    let rec loop (queue: Tree list) acc =
        match queue with
        | [] -> List.rev acc
        | Empty :: rest -> loop rest acc
        | Node(v, l, r) :: rest -> loop (rest @ [ l; r ]) (v :: acc)
    loop [ t ] []

// level order, read backwards
let bottomUpOrder t = levelorder t |> List.rev

let show (label: string) (values: int list) =
    printfn "%s %s" label (values |> List.map string |> String.concat " ")

let tree =
    Node(1,
         Node(2, Node(4, leaf 7, Empty), leaf 5),
         Node(3, Node(6, leaf 8, leaf 9), Empty))

show "  preorder:" (preorder tree)
show "   inorder:" (inorder tree)
show " postorder:" (postorder tree)
show "levelorder:" (levelorder tree)
printfn ""
printfn "The generalisation of function dfs allows:"
show "    reverse_preorder:" (reversePreorder tree)
printfn "The generalisation of function ls allows:"
show "     bottom_up_order:" (bottomUpOrder tree)
