# Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
mut m = "0"
print $m
for _ in 0..<6 {
    let flipped = ($m | split chars | each {|c| if $c == "0" { "1" } else { "0" } } | str join)
    $m = $m + $flipped
    print $m
}
