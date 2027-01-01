# Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D102): the run times go to stderr, as in the other languages.
const MAXN = 7

# All arrangements of 0..<n by position, in lexicographic order (like itertools.permutations(range(n))).
def idx-perms [n: int]: nothing -> list<list<int>> {
    mut cur: list<list<int>> = [[]]
    for _ in 0..<$n {
        $cur = ($cur | each {|p| 0..<$n | where {|i| $i not-in $p } | each {|i| $p | append $i } } | flatten)
    }
    $cur
}

# All arrangements of the characters of s by position, in lexicographic index order.
def permutations [s: string]: nothing -> list<string> {
    let chars = ($s | split chars)
    idx-perms ($chars | length) | each {|ip| $ip | each {|i| $chars | get $i } | str join }
}

def all-chars [n: int]: nothing -> string {
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ" | str substring 0..<$n
}

def check [sp: string, allperms: list<string>] {
    for p in $allperms {
        if not ($sp | str contains $p) { error make { msg: "Not every permutation is in the superpermutation" } }
    }
}

# Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
def s-perm0 [n: int]: nothing -> string {
    let allperms = (permutations (all-chars $n))
    let ipt = (0..<$n | each {|k| idx-perms $k })
    mut sp = ($allperms | first)
    mut tofind = ($allperms | skip 1 | reduce --fold {} {|p, acc| $acc | insert $p true })
    while ($tofind | is-not-empty) {
        mut done = false
        mut skip = 1
        while $skip < $n and not $done {
            let len = ($sp | str length)
            let tail = ($sp | str substring ($len - $n)..<($len - $n + $skip))
            let tchars = ($tail | split chars)
            let keep = ($sp | str substring ($len - $n + $skip)..)
            for ip in ($ipt | get $skip) {
                let trial_add = ($ip | each {|i| $tchars | get $i } | str join)
                let trial_perm = $keep + $trial_add
                if ($tofind | get -o $trial_perm) == true {
                    $sp = $sp + $trial_add
                    $tofind = ($tofind | reject $trial_perm)
                    $done = true
                    break
                }
            }
            $skip += 1
        }
        if not $done { error make { msg: "no progress" } }
    }
    check $sp $allperms
    $sp
}

# Concatenate all perms, last to first, if not already part of the concatenation.
def s-perm1 [n: int]: nothing -> string {
    let allperms = (permutations (all-chars $n) | sort)
    mut sp = ""
    for p in ($allperms | reverse) {
        if not ($sp | str contains $p) { $sp = $sp + $p }
    }
    check $sp $allperms
    $sp
}

# Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
def s-perm2 [n: int]: nothing -> string {
    let allperms = (permutations (all-chars $n) | sort)
    mut sp = ""
    mut lo = 0
    mut hi = ($allperms | length)   # perms[lo..<hi] remain
    while $lo < $hi {
        let a = ($allperms | get $lo)
        $lo += 1
        if not ($sp | str contains $a) { $sp = $sp + $a }
        if $lo < $hi {
            $hi -= 1
            let b = ($allperms | get $hi)
            if not ($sp | str contains $b) { $sp = $sp + $b }
        }
    }
    check $sp $allperms
    $sp
}

# First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
def s-perm3 [n: int, sign: int]: nothing -> string {
    let allperms = (permutations (all-chars $n) | sort)
    mut perms = ($allperms | each {|p| { s: $p, c: ($p | split chars) } })
    mut sp = ""
    while ($perms | is-not-empty) {
        let len = ($sp | str length)
        let lastn = (if $len < $n { $sp } else { $sp | str substring ($len - $n).. })
        let lchars = ($lastn | split chars)
        let scores = ($perms | each {|p| $p.c | zip $lchars | where {|x| $x.0 == $x.1 } | length })
        let target = (if $sign > 0 { $scores | math max } else { $scores | math min })
        let best = ($scores | enumerate | where item == $target | first | get index)
        let nxt = ($perms | get $best | get s)
        $perms = ($perms | drop nth $best)
        if not ($sp | str contains $nxt) { $sp = $sp + $nxt }
    }
    check $sp $allperms
    $sp
}

def pad-left [s: string, w: int]: nothing -> string {
    let k = $w - ($s | str length)
    if $k > 0 { ("" | fill --width $k) + $s } else { $s }
}

def main [] {
    let algos = [
        { name: "s_perm0", doc: "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars" }
        { name: "s_perm1", doc: "Uses algorithm of concatenating all perms in order if not already part\nof concatenation." }
        { name: "s_perm2", doc: "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation." }
        { name: "s_perm3_max", doc: "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ..." }
        { name: "s_perm3_min", doc: "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ..." }
    ]
    mut longest = []
    mut f = 1
    for n in 0..$MAXN {
        if $n > 0 { $f = $f * $n }
        $longest = ($longest | append ($f * $n))
    }

    print "Generate a short Superpermutation of n characters A... as a string using various algorithms."
    mut weights = []
    mut runtimes = []
    for a in $algos {
        print $"\n###\n### ($a.name)\n###"
        print $"\n($a.doc)\n"
        mut weight = 1.0
        mut runtime = 0sec
        for n in 1..$MAXN {
            let start = (date now)
            let sp = (match $a.name {
                "s_perm0" => { s-perm0 $n }
                "s_perm1" => { s-perm1 $n }
                "s_perm2" => { s-perm2 $n }
                "s_perm3_max" => { s-perm3 $n 1 }
                _ => { s-perm3 $n (-1) }
            })
            $runtime = $runtime + ((date now) - $start)
            let len = ($sp | str length)
            let mx = ($longest | get $n)
            let r = ($len | into float) / ($mx | into float)
            let wt = $r * $r
            print $"  For N=($n): SP length (pad-left ($len | into string) 5) Max: (pad-left ($mx | into string) 5) Weight: (pad-left ($wt | into string --decimals 2) 5)"
            $weight = $weight * $wt
        }
        $weight = 1.0 / ($weight ** (1.0 / $MAXN))
        print $"(pad-left '' 29) Overall Weight: (pad-left ($weight | into string --decimals 2) 5)"
        $weights = ($weights | append { name: $a.name, weight: $weight })
        let seconds = $runtime / 1sec
        print -e $"  ($a.name): ($seconds | into string --decimals 1) seconds"
        $runtimes = ($runtimes | append { name: $a.name, seconds: $seconds })
    }

    print "\n###\n### Algorithms ordered by shortest superpermutations first\n###"
    for w in ($weights | sort-by weight --reverse) {
        print $"(pad-left $w.name 12) \(($w.weight | into string --decimals 3)\)"
    }

    print -e "\n###\n### Algorithms ordered by shortest runtime first\n###"
    for r in ($runtimes | sort-by seconds) {
        print -e $"(pad-left $r.name 12) \(($r.seconds | into string --decimals 3)\)"
    }
}
