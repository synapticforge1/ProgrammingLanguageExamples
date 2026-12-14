// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Node<'T> =
    { mutable Value: 'T
      mutable Next: Node<'T> option }

let insertAfter (prev: Node<'T>) (value: 'T) =
    prev.Next <- Some { Value = value; Next = prev.Next }

let show (head: Node<char>) =
    let rec parts (n: Node<char>) =
        match n.Next with
        | None -> [ string n.Value ]
        | Some nx -> string n.Value :: parts nx
    printfn "%s" (String.concat " -> " (parts head))

let b = { Value = 'B'; Next = None }
let a = { Value = 'A'; Next = Some b }
show a
insertAfter a 'C'     // A -> C -> B
show a
insertAfter b 'D'     // A -> C -> B -> D
show a
