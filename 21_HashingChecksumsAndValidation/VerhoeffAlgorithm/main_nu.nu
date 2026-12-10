# Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const MULTIPLICATION_TABLE = [
    [0 1 2 3 4 5 6 7 8 9]
    [1 2 3 4 0 6 7 8 9 5]
    [2 3 4 0 1 7 8 9 5 6]
    [3 4 0 1 2 8 9 5 6 7]
    [4 0 1 2 3 9 5 6 7 8]
    [5 9 8 7 6 0 4 3 2 1]
    [6 5 9 8 7 1 0 4 3 2]
    [7 6 5 9 8 2 1 0 4 3]
    [8 7 6 5 9 3 2 1 0 4]
    [9 8 7 6 5 4 3 2 1 0]
]

const INV = [0 4 3 2 1 5 6 7 8 9]

const PERMUTATION_TABLE = [
    [0 1 2 3 4 5 6 7 8 9]
    [1 5 7 6 2 8 3 0 9 4]
    [5 8 0 3 7 9 6 1 4 2]
    [8 9 1 6 0 4 3 5 2 7]
    [9 4 5 3 1 2 6 8 7 0]
    [4 2 8 6 5 7 3 9 0 1]
    [2 7 9 3 8 0 6 4 1 5]
    [7 0 4 6 9 1 3 2 5 8]
]

# Validation: true if the last digit of n is a correct check digit.
# Check digit mode: the check digit for n. n is a digit string (any length).
def verhoeff-checksum [n: string, validate: bool, terse: bool, verbose: bool] {
    if $verbose {
        let kind = if $validate { "Validation" } else { "Check digit" }
        print $"\n($kind) calculations for ($n):\n\n i  ni  p[i,ni]   c\n------------------"
    }
    mut c = 0
    let digits = (if $validate { $n } else { $n + "0" }) | split chars | reverse
    mut i = 0
    for ch in $digits {
        let ni = $ch | into int
        let p = $PERMUTATION_TABLE | get ($i mod 8) | get $ni
        $c = $MULTIPLICATION_TABLE | get $c | get $p
        if $verbose {
            let idx = $i | into string | fill --alignment right --width 2
            print $"($idx)  ($ch)      ($p)    ($c)"
        }
        $i += 1
    }
    let invc = $INV | get $c
    if $verbose and (not $validate) {
        print $"\ninv\(($c)\) = ($invc)"
    }
    if not $terse {
        if $validate {
            let word = if $c == 0 { "correct" } else { "incorrect" }
            print $"\nThe validation for '($n)' is ($word)."
        } else {
            print $"\nThe check digit for '($n)' is ($invc)."
        }
    }
    if $validate { $c == 0 } else { $invc }
}

let test_cases = [
    ["236" false false true]
    ["2363" true false true]
    ["2369" true false true]
    ["12345" false false true]
    ["123451" true false true]
    ["123459" true false true]
    ["123456789012" false false false]
    ["1234567890120" true false false]
    ["1234567890129" true false false]
]

for t in $test_cases {
    verhoeff-checksum ($t | get 0) ($t | get 1) ($t | get 2) ($t | get 3) | ignore
}
