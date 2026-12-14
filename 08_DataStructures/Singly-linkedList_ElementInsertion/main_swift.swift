// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    var data: String
    var next: Node?
    init(_ data: String, _ next: Node? = nil) {
        self.data = data
        self.next = next
    }
}

func insertAfter(_ anchor: Node, _ newNode: Node) {
    newNode.next = anchor.next
    anchor.next = newNode
}

func show(_ head: Node?) {
    var parts: [String] = []
    var p = head
    while let n = p {
        parts.append(n.data)
        p = n.next
    }
    print(parts.joined(separator: " -> "))
}

let b = Node("B")
let a = Node("A", b)
show(a)
insertAfter(a, Node("C"))
show(a)
insertAfter(b, Node("D"))
show(a)
