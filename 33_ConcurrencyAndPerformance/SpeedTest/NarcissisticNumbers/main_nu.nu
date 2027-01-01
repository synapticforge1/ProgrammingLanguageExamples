# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The results go to stdout, the times to stderr.

# Tests every number; takes the digits off with division and looks their powers up in a table.
def by-division [max_len: int] {
    mut found = []
    for length in 1..$max_len {
        let power = 0..9 | each {|d| $d ** $length }
        for n in (if $length == 1 { 0 } else { 10 ** ($length - 1) })..<(10 ** $length) {
            mut rest = $n
            mut total = 0
            while $rest > 0 {
                $total += ($power | get ($rest mod 10))
                $rest = $rest // 10
            }
            if $total == $n { $found ++= [$n] }
        }
    }
    $found
}

# Tests every number; reads the digits from its text and computes each power again.
def by-text [max_len: int] {
    mut found = []
    for n in 0..<(10 ** $max_len) {
        let digits = $n | into string | split chars
        let length = $digits | length
        mut total = 0
        for c in $digits { $total += ($c | into int) ** $length }
        if $total == $n { $found ++= [$n] }
    }
    $found
}

# Adds `places` more digits, none larger than `digit`, and returns the narcissistic sums.
# A sum is narcissistic when its own digits, sorted, are the combination that made it.
def extend [places: int, digit: int, total: int, chosen: string, power: list<int>]: nothing -> list<int> {
    if $places == 0 {
        let text = $total | into string
        if ($text | str length) != ($chosen | str length) { return [] }
        return (if ($text | split chars | sort --reverse | str join) == $chosen { [$total] } else { [] })
    }
    mut found = []
    for d in 0..$digit {
        $found ++= (extend ($places - 1) $d ($total + ($power | get $d)) $"($chosen)($d)" $power)
    }
    $found
}

# Tries each combination of digits once.
def by-combinations [max_len: int] {
    1..$max_len | each {|length| extend $length 9 0 "" (0..9 | each {|d| $d ** $length }) } | flatten | sort
}

def report [name: string, max_len: int, search: closure] {
    let start = date now
    let found = do $search $max_len
    let ms = ((date now) - $start) / 1ms
    print $"($name), up to ($max_len) digits: ($found | length) found"
    print ($found | str join " ")
    print --stderr $"($name), up to ($max_len) digits: ($ms) ms"
}

report "Every number, by division" 6 {|n| by-division $n }
report "Every number, by text" 6 {|n| by-text $n }
report "Each combination of digits" 6 {|n| by-combinations $n }
report "Each combination of digits" 15 {|n| by-combinations $n }
