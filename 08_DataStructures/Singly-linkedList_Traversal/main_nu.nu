# Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no mutable references, so an element is a record {value, next} and the list is a table of
# elements: a record's "next" is the index of the following element (-1 for none).
let nodes = [
    {value: "big", next: 1}
    {value: "fjords", next: 2}
    {value: "vex", next: 3}
    {value: "quick", next: 4}
    {value: "waltz", next: 5}
    {value: "nymph", next: -1}
]
mut parts = []
mut i = 0
while $i >= 0 {
    let n = ($nodes | get $i)
    $parts = ($parts | append $n.value)
    $i = $n.next
}
print ($parts | str join ' -> ')
