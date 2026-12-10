# Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Neighbour lists of the words in $poss: two words are neighbours when they share a pattern such as "b_y".
# Returns the edges sorted by (a, b), so neighbours come in word-list order.
def edges [poss: list<string>, len: int] {
    let rows = ($poss | enumerate | each {|r|
        0..<$len | each {|j|
            let p = (($r.item | str substring 0..<$j) + "_" + ($r.item | str substring ($j + 1)..))
            {p: $p, i: $r.index}
        }
    } | flatten)
    $rows | group-by p | values | each {|bucket|
        let ids = ($bucket | get i)
        $ids | each {|a| $ids | where {|b| $b != $a} | each {|b| {a: $a, b: $b}}} | flatten
    } | flatten | sort-by a b
}

# Breadth-first search over the words of the same length, neighbours in word-list order.
def word-ladder [words: list<string>, from: string, to: string] {
    let len = ($from | str length)
    let poss = ($words | where {|w| ($w | str length) == $len})
    let s = ($poss | enumerate | where item == $from | get index)
    let t = ($poss | enumerate | where item == $to | get index)
    if ($s | is-empty) { print $"Word '($from)' not in dictionary."; return }
    if ($t | is-empty) { print $"Word '($to)' not in dictionary."; return }
    let s = ($s | first)
    let t = ($t | first)
    let n = ($poss | length)
    let es = (edges $poss $len)
    let ea = ($es | get a)
    let eb = ($es | get b)
    # start offset and count of the edges of each word
    mut first = (0..<$n | each {0})
    mut cnt = (0..<$n | each {0})
    mut k = 0
    for a in $ea {
        if ($cnt | get $a) == 0 { $first = ($first | update $a $k) }
        $cnt = ($cnt | update $a (($cnt | get $a) + 1))
        $k += 1
    }
    mut parent = (0..<$n | each {-2})
    $parent = ($parent | update $s (-1))
    mut queue = [$s]
    mut head = 0
    mut found = false
    while $head < ($queue | length) and not $found {
        let cur = ($queue | get $head)
        $head += 1
        let f = ($first | get $cur)
        let c = ($cnt | get $cur)
        mut j = 0
        while $j < $c and not $found {
            let nb = ($eb | get ($f + $j))
            if ($parent | get $nb) == -2 {
                $parent = ($parent | update $nb $cur)
                if $nb == $t { $found = true } else { $queue = ($queue | append $nb) }
            }
            $j += 1
        }
    }
    if not $found {
        print $"($from) can not be turned into ($to)"
        return
    }
    mut path = []
    mut x = $t
    while $x != -1 {
        $path = ($path | prepend ($poss | get $x))
        $x = ($parent | get $x)
    }
    print ($path | str join " -> ")
}

let words = (open --raw rsc/unixdict.txt | lines | each {|w| $w | str trim | str downcase} | where {|w| $w != ""})
for p in [[boy man] [girl lady] [john jane] [alien drool] [child adult]] {
    word-ladder $words ($p | get 0) ($p | get 1)
}
