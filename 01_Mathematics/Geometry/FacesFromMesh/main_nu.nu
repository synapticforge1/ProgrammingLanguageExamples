# Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
# Transliterated from main_ts.ts (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def rotation-equal [a: list<int>, b: list<int>] {
    let n = ($a | length)
    let idx = (0..<$n | each {|i| $i })
    $idx | any {|r| $idx | all {|i| ($a | get (($r + $i) mod $n)) == ($b | get $i) } }
}

# Checks if two perimeters are equal by rotation or reflection.
def perim-equal [p1: list<int>, p2: list<int>] {
    if ($p1 | length) != ($p2 | length) { return false }
    if not ($p1 | all {|x| $x in $p2 }) or not ($p2 | all {|x| $x in $p1 }) { return false }
    if (rotation-equal $p1 $p2) { return true }
    rotation-equal $p1 ($p2 | reverse)
}

def sorted-edges [e: list<list<int>>] {
    $e | sort-by {|x| $x.0 * 1000 + $x.1 }
}

# Converts a collection of edges into an ordered perimeter sequence; ok is false for an invalid edge format.
def edge-to-periphery [e: list<list<int>>] {
    mut edges = (sorted-edges $e)
    let first = ($edges | first)
    $edges = ($edges | skip 1)
    mut p = [$first.0, $first.1]
    mut last = $first.1
    mut failed = false
    while (not $failed) and ($edges | is-not-empty) {
        mut idx = -1
        for n in 0..<($edges | length) {
            let ed = ($edges | get $n)
            if $idx == -1 and ($ed.0 == $last or $ed.1 == $last) { $idx = $n }
        }
        if $idx == -1 {
            $failed = true
        } else {
            let ed = ($edges | get $idx)
            let nxt = if $ed.0 == $last { $ed.1 } else { $ed.0 }
            $p = ($p | append $nxt)
            $last = $nxt
            $edges = ($edges | drop nth $idx)
        }
    }
    if $failed { {ok: false, p: []} } else { {ok: true, p: ($p | drop 1)} }
}

def op [equal: bool] { if $equal { "==" } else { "!=" } }

print "Perimeter format equality checks:"
print $"  Q (op (perim-equal [8, 1, 3] [1, 3, 8])) R"
print $"  U (op (perim-equal [18, 8, 14, 10, 12, 17, 19] [8, 14, 10, 12, 17, 19, 18])) V"

print "\nEdge to perimeter format translations:"
let faces = [
    {name: "E", edges: [[1, 11], [7, 11], [1, 7]]},
    {name: "F", edges: [[11, 23], [1, 17], [17, 23], [1, 11]]},
    {name: "G", edges: [[8, 14], [17, 19], [10, 12], [10, 14], [12, 17], [8, 18], [18, 19]]},
    {name: "H", edges: [[1, 3], [9, 11], [3, 11], [1, 11]]}
]
for face in $faces {
    let shown = (sorted-edges $face.edges | each {|x| "(" + ($x.0 | into string) + ", " + ($x.1 | into string) + ")" } | str join ", ")
    print ("  " + $face.name + ": {" + $shown + "}")
    let result = (edge-to-periphery $face.edges)
    if $result.ok {
        print ("     -> [" + ($result.p | each {|x| $x | into string } | str join ", ") + "]")
    } else {
        print "     -> >>>Error! Invalid edge format<<<"
    }
}
