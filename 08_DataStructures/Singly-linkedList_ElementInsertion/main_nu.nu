# Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no mutable references, so an element is a record {value, next} and the list is a table of
# elements: "next" is the index of the following element (-1 for none). Inserting appends the new element to the
# table and re-points the anchor's link at it; the new element takes over the anchor's old successor.
def show [nodes: list<record<value: string, next: int>>] {
    mut parts = []
    mut i = 0
    while $i >= 0 {
        let n = ($nodes | get $i)
        $parts = ($parts | append $n.value)
        $i = $n.next
    }
    print ($parts | str join ' -> ')
}

def insert-after [nodes: list<record<value: string, next: int>>, at: int, item: string] {
    let new_index = ($nodes | length)
    let old_next = ($nodes | get $at | get next)
    $nodes
    | update $at {|n| $n | update next $new_index }
    | append {value: $item, next: $old_next}
}

mut nodes = [{value: "A", next: 1}, {value: "B", next: -1}]
show $nodes
$nodes = (insert-after $nodes 0 "C")   # insert C following A: A -> C -> B
show $nodes
$nodes = (insert-after $nodes 1 "D")   # insert D following B: A -> C -> B -> D
show $nodes
