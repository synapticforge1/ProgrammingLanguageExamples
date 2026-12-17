# Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = [1 2 2 3 4 4 5]

# There is no output as 'prev' is created anew each time
# around the loop and set to zero.
for i in 0..<($s | length) {
    let curr = $s | get $i
    mut prev = 0
    if $i > 0 and $curr == $prev {
        print $i
    }
    $prev = $curr
}

# Now 'prev' is created only once and reassigned
# each time around the loop producing the desired output.
mut prev = 0
for i in 0..<($s | length) {
    let curr = $s | get $i
    if $i > 0 and $curr == $prev {
        print $i
    }
    $prev = $curr
}
