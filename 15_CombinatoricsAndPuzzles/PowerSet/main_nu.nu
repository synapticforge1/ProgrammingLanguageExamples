# Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def repr-sets [r: list] {
    let parts = ($r | each {|x| $"[($x | str join ', ')]" })
    $"[($parts | str join ', ')]"
}

def powersetlist [s: list<int>] {
    mut r = [[]]
    for e in $s {
        print $"r: (repr-sets $r | fill --alignment left --width 55) e: ($e)"
        $r = ($r | append ($r | each {|x| $x | append $e }))
    }
    $r
}

let s = [0 1 2 3]
let r = (powersetlist $s)
print ("\npowersetlist([" + ($s | str join ", ") + "]) =\n  " + (repr-sets $r))
