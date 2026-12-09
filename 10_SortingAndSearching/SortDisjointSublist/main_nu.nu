# Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sort-disjoint [values: list<int>, indices: list<int>] {
    let idx = ($indices | sort)
    let sub = ($idx | each {|i| $values | get $i } | sort)
    mut out = $values
    for k in 0..<($idx | length) {
        $out = ($out | update ($idx | get $k) ($sub | get $k))
    }
    $out
}

let d = (sort-disjoint [7 6 5 4 3 2 1 0] [6 1 7])
print $"[($d | str join ', ')]"
