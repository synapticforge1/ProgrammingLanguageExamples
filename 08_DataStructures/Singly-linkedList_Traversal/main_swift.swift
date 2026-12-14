// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    var value: String
    var next: Node?
    init(_ value: String, _ next: Node? = nil) {
        self.value = value
        self.next = next
    }
}

let first = Node("big", Node("fjords", Node("vex", Node("quick", Node("waltz", Node("nymph"))))))

var parts: [String] = []
var current: Node? = first
while let node = current {
    parts.append(node.value)
    current = node.next
}
print(parts.joined(separator: " -> "))
