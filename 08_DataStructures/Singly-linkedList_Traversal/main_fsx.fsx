// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Node<'T> =
    { Value: 'T
      Next: Node<'T> option }

let list =
    List.foldBack
        (fun w next -> Some { Value = w; Next = next })
        [ "big"; "fjords"; "vex"; "quick"; "waltz"; "nymph" ]
        None

let rec traverse (node: Node<string> option) =
    match node with
    | None -> []
    | Some n -> n.Value :: traverse n.Next

printfn "%s" (String.concat " -> " (traverse list))
