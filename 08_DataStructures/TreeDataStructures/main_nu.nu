# Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# nest form: {name: string, children: list}; indent form: a list of {depth, name}

# Python repr of a nest node: ('name', [child, ...])
def repr-node [n: record] {
    "('" + $n.name + "', " + (repr-list $n.children) + ")"
}

def repr-list [kids: list] {
    "[" + ($kids | each {|k| repr-node $k } | str join ", ") + "]"
}

# pprint with width 25: break what does not fit
def pp [n: record, indent: int, allow: int] {
    let r = (repr-node $n)
    if ($r | str length) <= (25 - $indent - $allow) { return $r }
    "('" + $n.name + "',\n" + (' ' | fill -w ($indent + 1)) + (pp-list $n.children ($indent + 1) ($allow + 1)) + ")"
}

def pp-list [kids: list, indent: int, allow: int] {
    let r = (repr-list $kids)
    if ($r | str length) <= (25 - $indent - $allow) { return $r }
    let last = ($kids | length) - 1
    let parts = ($kids | enumerate | each {|e| pp $e.item ($indent + 1) (if $e.index == $last { $allow + 1 } else { 1 }) })
    "[" + ($parts | str join (",\n" + (' ' | fill -w ($indent + 1)))) + "]"
}

def pp-indent [flat: list] {
    let items = ($flat | each {|it| "(" + ($it.depth | into string) + ", '" + $it.name + "')" })
    let one = "[" + ($items | str join ", ") + "]"
    if ($one | str length) <= 25 { $one } else { "[" + ($items | str join ",\n ") + "]" }
}

def to-indent [node: record, depth: int] {
    mut flat = [{depth: $depth, name: $node.name}]
    for child in $node.children {
        $flat = ($flat | append (to-indent $child ($depth + 1)))
    }
    $flat
}

# Builds the children (and their descendants) at this depth from flat[pos..]; returns {kids, pos}.
def to-nest [flat: list, pos: int, depth: int] {
    mut p = $pos
    mut kids = []
    while $p < ($flat | length) and ($flat | get $p).depth == $depth {
        let name = ($flat | get $p).name
        let sub = (to-nest $flat ($p + 1) ($depth + 1))
        $kids = ($kids | append {name: $name, children: $sub.kids})
        $p = $sub.pos
    }
    {kids: $kids, pos: $p}
}

print "Start Nest format:"
let nest = {name: "RosettaCode", children: [
    {name: "rocks", children: [
        {name: "code", children: []},
        {name: "comparison", children: []},
        {name: "wiki", children: []}]},
    {name: "mocks", children: [{name: "trolling", children: []}]}]}
print (pp $nest 0 0)

print "\n... To Indent format:"
let as_ind = (to-indent $nest 0)
print (pp-indent $as_ind)

print "\n... To Nest format:"
let as_nest = {name: ($as_ind | first).name, children: (to-nest $as_ind 1 1).kids}
print (pp $as_nest 0 0)

if $nest != $as_nest { print "Whoops round-trip issues" }
