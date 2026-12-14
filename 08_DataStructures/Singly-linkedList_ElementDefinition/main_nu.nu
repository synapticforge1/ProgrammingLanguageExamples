# Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no mutable references, so an element is a record {value, next} and the list is a table of
# elements: a record's "next" is the index of the following element (-1 for none), and the table is rebuilt on change.
def show [nodes: list<record<value: int, next: int>>] {
    mut parts = []
    mut i = 0
    while $i >= 0 {
        let n = ($nodes | get $i)
        $parts = ($parts | append ($n.value | into string))
        $i = $n.next
    }
    print ($parts | str join ' -> ')
}

mut nodes = [{value: 1, next: 1}, {value: 2, next: 2}, {value: 3, next: -1}]
show $nodes
$nodes = ($nodes | update 1 {|n| $n | update value 20 })   # the data member is mutable
show $nodes
let after = ($nodes | get ($nodes | get 0 | get next) | get next)
$nodes = ($nodes | update 0 {|n| $n | update next $after })   # so is the link: unlink the middle element
show $nodes
