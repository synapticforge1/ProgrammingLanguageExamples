// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Node<'T> =
    { mutable Value: 'T
      mutable Next: Node<'T> option }

let show (head: Node<int>) =
    let rec parts (n: Node<int>) =
        match n.Next with
        | None -> [ string n.Value ]
        | Some nx -> string n.Value :: parts nx
    printfn "%s" (String.concat " -> " (parts head))

let third = { Value = 3; Next = None }
let second = { Value = 2; Next = Some third }
let head = { Value = 1; Next = Some second }
show head
second.Value <- 20                    // the data member is mutable
show head
head.Next <- second.Next              // so is the link: unlink the middle element
show head
