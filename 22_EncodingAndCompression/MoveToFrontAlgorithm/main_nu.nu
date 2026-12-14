# Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def m2f_e [s: string] {
    mut st = ('abcdefghijklmnopqrstuvwxyz' | split chars)
    mut out = []
    for ch in ($s | split chars) {
        let i = ($st | enumerate | where item == $ch | first | get index)
        $out = ($out | append $i)
        $st = ($st | enumerate | where index != $i | get item | prepend $ch)
    }
    $out
}

def m2f_d [sq: list<int>] {
    mut st = ('abcdefghijklmnopqrstuvwxyz' | split chars)
    mut out = []
    for i in $sq {
        let ch = ($st | get $i)
        $out = ($out | append $ch)
        $st = ($st | enumerate | where index != $i | get item | prepend $ch)
    }
    $out | str join
}

for s in ['broood', 'bananaaa', 'hiphophiphop'] {
    let encode = (m2f_e $s)
    let decode = (m2f_d $encode)
    let quoted = ($"'($s)'" | fill --alignment right --width 14)
    print $"($quoted) encodes to [($encode | str join ', ')], decodes back to '($decode)'"
    if $decode != $s { error make {msg: "Whoops!"} }
}
