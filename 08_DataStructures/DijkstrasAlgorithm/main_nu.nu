# Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Directed graph from the task: [start, end, cost]
def dijkstra [edges: list, source: string, dest: string] {
    let inf = 1000000000
    let vertices = ($edges | each {|e| [$e.0 $e.1]} | flatten | uniq)
    mut dist = ($vertices | each {|v| [$v (if $v == $source { 0 } else { $inf })]} | into record)
    mut previous = ($vertices | each {|v| [$v ""]} | into record)
    mut q = $vertices

    while ($q | length) > 0 {
        # vertex of q with the smallest distance
        let d = $dist
        let u = ($q | sort-by {|v| $d | get $v} | first)
        let du = ($d | get $u)
        $q = ($q | where {|v| $v != $u})
        if $du == $inf or $u == $dest { break }

        for e in ($edges | where {|e| $e.0 == $u}) {
            let v = $e.1
            let alt = $du + $e.2
            if $alt < ($dist | get $v) {
                $dist = ($dist | upsert $v $alt)
                $previous = ($previous | upsert $v $u)
            }
        }
    }

    mut path = [$dest]
    mut cur = $dest
    loop {
        let p = ($previous | get $cur)
        if $p == "" { break }
        $path = ($path | prepend $p)
        $cur = $p
    }
    $path
}

let edges = [
    [a b 7] [a c 9] [a f 14] [b c 10] [b d 15]
    [c d 11] [c f 2] [d e 6] [e f 9]
]
let path = (dijkstra $edges "a" "e")
print $"[($path | each {|v| $"'($v)'"} | str join ', ')]"
