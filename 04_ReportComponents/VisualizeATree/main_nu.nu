# Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def is-tuple [t: any] { ($t | describe --detailed | get type) == "list" }

def flat [t: any] {
    if (is-tuple $t) { "(" + ($t | each {|e| flat $e } | str join ", ") + ")" } else { $t | into string }
}

# A tuple prints "(", its elements one per line at one column further in, and ")".
def pprint [t: any, indent: int] {
    if (is-tuple $t) {
        let pad = (1..($indent + 1) | each { " " } | str join)
        "(" + ($t | each {|e| pprint $e ($indent + 1) } | str join (",\n" + $pad)) + ")"
    } else {
        $t | into string
    }
}

let trees = [
    [1 2 3 4 5 6 7 8]
    [1 [[2 3] [4 [5 [[6 7] 8]]]]]
    [[[[1 2] 3] 4] 5 6 7 8]
]
for tree in $trees {
    print $"\nTree (flat $tree) can be pprint'd as:"
    print (pprint $tree 0)
}
