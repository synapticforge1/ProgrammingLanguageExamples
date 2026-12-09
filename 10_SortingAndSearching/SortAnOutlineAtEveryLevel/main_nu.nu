# Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# like the Python split_line: all-blank lines give (line, " ")
def split-line [line: string] {
    let idx = ($line | split chars | enumerate | where {|r| $r.item != " " and $r.item != "\t" } | each {|r| $r.index } | get 0?)
    if $idx == null {
        {blank: $line, content: " "}
    } else {
        {blank: ($line | str substring 0..<$idx), content: ($line | str substring $idx..)}
    }
}

def parse [text: string] {
    let lines = ($text | split row "\n")
    mut indent = "    "
    for l in $lines {
        let b = (split-line $l).blank
        if ($b | str length) > 0 {
            $indent = $b
            break
        }
    }
    if ($indent | str contains " ") and ($indent | str contains "\t") {
        error make {msg: "Mixed tabs and spaces are not allowed"}
    }
    let ilen = ($indent | str length)
    mut nodes = [{text: "", level: 0, parent: -1}]
    mut parent = 0
    mut prev = 0
    for it in ($lines | enumerate) {
        let i = $it.index
        let sl = (split-line $it.item)
        let blen = ($sl.blank | str length)
        let cur = $blen // $ilen
        if $cur * $ilen != $blen {
            error make {msg: $"Invalid indentation on line ($i)"}
        }
        if $cur > $prev {
            $parent = $i
        } else if $cur < $prev {
            $parent = ($nodes | enumerate | where {|r| $r.item.level == $cur } | last | get index)
        }
        $prev = $cur
        $nodes = ($nodes | append {text: $sl.content, level: ($cur + 1), parent: $parent})
    }
    {nodes: $nodes, indent: $indent}
}

# mode: 0 as given, 1 ascending, 2 descending
def render [nodes: list, indent: string, n: int, mode: int] {
    let nd = ($nodes | get $n)
    let pad = (0..<$nd.level | each {|_| $indent } | str join)
    mut out = $"($pad)($nd.text)\n"
    mut kids = ($nodes | enumerate | where {|r| $r.item.parent == $n } | each {|r| $r.index })
    if $mode == 1 {
        $kids = ($kids | sort-by {|i| $nodes | get $i | get text })
    } else if $mode == 2 {
        $kids = ($kids | sort-by {|i| $nodes | get $i | get text } | reverse)
    }
    for k in $kids {
        $out = $out + (render $nodes $indent $k $mode)
    }
    $out
}

def show [title: string, o: record, mode: int] {
    print $"($title)(render $o.nodes $o.indent 0 $mode)"
}

let spaces = (parse "\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
let tabs = (parse "\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
show "Given the text containing spaces: " $spaces 0
show "The ascending sorted text is: " $spaces 1
show "The descending sorted text is: " $spaces 2
show "Given the text containing tabs: " $tabs 0
show "The ascending sorted text is: " $tabs 1
show "The descending sorted text is: " $tabs 2

print "Trying to parse the first bad outline:"
try {
    parse "\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu" | ignore
} catch {|e| print $"Error: ($e.msg)" }
print "Trying to parse the second bad outline:"
try {
    parse "\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon" | ignore
} catch {|e| print $"Error: ($e.msg)" }
