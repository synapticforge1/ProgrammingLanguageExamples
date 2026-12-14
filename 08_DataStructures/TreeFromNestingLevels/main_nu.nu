# Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Python's pprint (width 9) is reproduced by pformat.

# Python's to_tree: returns the index reached and the list built.
def to-tree [x: list<int>, start: int, depth: int] {
    mut index = $start
    mut so_far = []
    while $index < ($x | length) {
        let this = ($x | get $index)
        if $this == $depth {
            $so_far = ($so_far | append $this)
        } else if $this > $depth {
            let r = (to-tree $x $index ($depth + 1))
            $index = $r.index
            $so_far = ($so_far | append [$r.node])
        } else {
            $index -= 1
            break
        }
        $index += 1
    }
    {index: $index, node: $so_far}
}

def is-list [n: any] {
    ($n | describe) | str starts-with "list"
}

# The one-line text of an int or a nested list, as Python prints it.
def repr [n: any] {
    if (is-list $n) {
        "[" + ($n | each {|e| repr $e } | str join ", ") + "]"
    } else {
        $n | into string
    }
}

# pprint's _format with width 9
def pformat [n: any, indent: int, allow: int] {
    let r = (repr $n)
    if not (is-list $n) or ($n | is-empty) or (($r | str length) <= (9 - $indent - $allow)) {
        $r
    } else {
        let last = ($n | length) - 1
        let parts = ($n | enumerate | each {|p|
            pformat $p.item ($indent + 1) (if $p.index == $last { $allow + 1 } else { 1 })
        })
        let sep = ",\n" + ("" | fill --width ($indent + 1) --character ' ')
        "[" + ($parts | str join $sep) + "]"
    }
}

let exercises = [
    [],
    [1, 2, 4],
    [3, 1, 3, 1],
    [1, 2, 3, 1],
    [3, 2, 1, 3],
    [3, 3, 3, 1, 1, 3, 3, 3],
]
for flat in $exercises {
    let nest = (to-tree $flat 0 1).node
    print $"(repr $flat) NESTS TO: (repr $nest)"
    print $" OR ((pformat $nest 0 0) | str replace --all "\n" "\n    ")\n"
}
