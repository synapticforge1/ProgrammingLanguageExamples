# Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Square of the euclidean distance.
def sqd [p: list, q: list] {
    $p | enumerate | reduce --fold 0.0 {|it, acc|
        let d = ($it.item - ($q | get $it.index))
        $acc + $d * $d
    }
}

# Construct the tree: sort on the split coordinate, take the median (largest index with the median value).
# A node is {dom, split, left, right}; an empty subtree is null.
def nk2 [split: int, exset: list] {
    if ($exset | is-empty) {
        return null
    }
    let s = ($exset | sort-by {|p| $p | get $split })
    let n = ($s | length)
    mut m = ($n // 2)
    let d = ($s | get $m)
    while ($m + 1) < $n and (($s | get ($m + 1) | get $split) == ($d | get $split)) {
        $m += 1
    }
    let s2 = (($split + 1) mod ($d | length))
    {
        dom: ($s | get $m)
        split: $split
        left: (nk2 $s2 ($s | first $m))
        right: (nk2 $s2 ($s | skip ($m + 1)))
    }
}

# Moore's table 6.4, with a count of the nodes visited: {nearest, dist, nodes}.
def nn [kd, target: list, max_dist_sqd: float] {
    if $kd == null {
        return {nearest: null, dist: inf, nodes: 0}
    }
    let s = $kd.split
    let pivot = $kd.dom
    let in_left = (($target | get $s) <= ($pivot | get $s))
    let nearer = (if $in_left { $kd.left } else { $kd.right })
    let further = (if $in_left { $kd.right } else { $kd.left })

    let r = (nn $nearer $target $max_dist_sqd)
    mut nearest = $r.nearest
    mut dist = $r.dist
    mut nodes = 1 + $r.nodes

    mut m = (if $dist < $max_dist_sqd { $dist } else { $max_dist_sqd })
    let gap = (($pivot | get $s) - ($target | get $s))
    if ($gap * $gap) > $m {
        return {nearest: $nearest, dist: $dist, nodes: $nodes}
    }
    let d = (sqd $pivot $target)
    if $d < $dist {
        $nearest = $pivot
        $dist = $d
        $m = $dist
    }
    let t = (nn $further $target $m)
    $nodes += $t.nodes
    if $t.dist < $dist {
        $nearest = $t.nearest
        $dist = $t.dist
    }
    {nearest: $nearest, dist: $dist, nodes: $nodes}
}

def fmt [p: list] {
    let parts = ($p | each {|c| $c | into string --decimals 6 } | str join ", ")
    $"[($parts)]"
}

def show_nearest [heading: string, root, p: list] {
    let r = (nn $root $p inf)
    print $"($heading):"
    print $"Point:            (fmt $p)"
    print $"Nearest neighbor: (fmt $r.nearest)"
    print $"Distance:         ($r.dist | math sqrt | into string --decimals 6)"
    print $"Nodes visited:    ($r.nodes)"
    print ""
}

let wp = [[2.0 3.0] [5.0 4.0] [9.0 6.0] [4.0 7.0] [8.0 1.0] [7.0 2.0]]
show_nearest "Wikipedia example data" (nk2 0 $wp) [9.0 2.0]

# minstd generator (start 1), so every language gets the same points
mut state = 1
mut cloud = []
for _ in 0..<1000 {
    mut point = []
    for _ in 0..<3 {
        $state = ($state * 48271) mod 2147483647
        $point = ($point | append (($state | into float) / 2147483647.0))
    }
    $cloud = ($cloud | append [$point])
}
mut query = []
for _ in 0..<3 {
    $state = ($state * 48271) mod 2147483647
    $query = ($query | append (($state | into float) / 2147483647.0))
}
show_nearest "k-d tree with 1000 random 3D points" (nk2 0 $cloud) $query
