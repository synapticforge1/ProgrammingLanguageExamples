# Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def counts [s: string] {
    $s | split chars | group-by {|c| $c } | transpose key value | reduce -f {} {|it, acc| $acc | insert $it.key ($it.value | length) }
}

let chars = "NDEOKGELW" | str downcase
let grid = counts $chars
let mid = $chars | split chars | get 4

let found = (open --raw rsc/unixdict.txt | str downcase | split words --min-word-length 1 | where {|w|
    let n = ($w | str length)
    if $n < 3 or $n > 9 or not ($w | str contains $mid) { return false }
    let c = counts $w
    $c | columns | all {|k| ($c | get $k) <= ($grid | get -o $k | default 0) }
})
print $"Found ($found | length) words:"
for w in $found { print $w }
