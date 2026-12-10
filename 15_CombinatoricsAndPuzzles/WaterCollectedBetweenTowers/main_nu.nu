# Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def water-collected [tower: list<int>] {
    let n = ($tower | length)
    mut highest_left = []
    mut highest_right = []
    for i in 0..<$n {
        let left = if $i == 0 { [0] } else { $tower | first $i }
        let right = if $i == ($n - 1) { [0] } else { $tower | skip ($i + 1) }
        $highest_left = ($highest_left | append ($left | math max))
        $highest_right = ($highest_right | append ($right | math max))
    }
    mut water_level = []
    for i in 0..<$n {
        let lo = ([($highest_left | get $i), ($highest_right | get $i)] | math min)
        let w = ([($lo - ($tower | get $i)), 0] | math max)
        $water_level = ($water_level | append $w)
    }
    print $"highest_left:   ($highest_left | to nuon --raw | str replace --all ',' ', ')"
    print $"highest_right:  ($highest_right | to nuon --raw | str replace --all ',' ', ')"
    print $"water_level:    ($water_level | to nuon --raw | str replace --all ',' ', ')"
    print $"tower_level:    ($tower | to nuon --raw | str replace --all ',' ', ')"
    print $"total_water:    ($water_level | math sum)"
    print ""
}

let towers = [
    [1 5 3 7 2]
    [5 3 7 2 6 4 5 9 1 2]
    [2 6 3 5 2 8 1 4 2 2 5 3 5 7 4 1]
    [5 5 5 5]
    [5 6 7 8]
    [8 7 7 6]
    [6 7 10 7 6]
]
for t in $towers {
    water-collected $t
}
