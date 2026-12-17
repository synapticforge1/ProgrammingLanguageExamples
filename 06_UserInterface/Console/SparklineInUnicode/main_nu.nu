# Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let bar = ["▁" "▂" "▃" "▄" "▅" "▆" "▇" "█"]

def sparkline [numbers: list<float>] {
    let mn = ($numbers | math min)
    let mx = ($numbers | math max)
    let extent = $mx - $mn
    let sp = ($numbers | each {|n| $bar | get ([7 (($n - $mn) / $extent * 8 | math floor | into int)] | math min) } | str join)
    [$mn $mx $sp]
}

for line in ["0 0 1 1" " 0 1 19 20" " 0 999 4000 4999 7000 7999" "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1" "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 "] {
    print $"\nNumbers: ($line)"
    let numbers = ($line | str trim | split row --regex '[\s,]+' | each {|s| $s | into float })
    let r = (sparkline $numbers)
    print $"  min: ($r.0 | into string --decimals 6); max: ($r.1 | into string --decimals 6)"
    print $"  ($r.2)"
}
