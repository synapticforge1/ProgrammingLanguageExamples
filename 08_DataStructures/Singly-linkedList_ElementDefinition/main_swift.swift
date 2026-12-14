// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Node<T> {
    var data: T
    var next: Node? = nil
    init(input: T) {
        data = input
        next = nil
    }
}

func show(_ head: Node<Int>?) {
    var parts: [String] = []
    var p = head
    while let n = p {
        parts.append(String(n.data))
        p = n.next
    }
    print(parts.joined(separator: " -> "))
}

let head = Node(input: 1)
let second = Node(input: 2)
let third = Node(input: 3)
head.next = second
second.next = third
show(head)
second.data = 20                 // the data member is mutable
show(head)
head.next = head.next!.next      // so is the link: unlink the middle element
show(head)
