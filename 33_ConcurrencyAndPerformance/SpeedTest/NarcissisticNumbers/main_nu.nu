# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
# narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
# The results go to stdout, the times to stderr.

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
    if $places > 11 { # large enough to spread over the processor's cores
        return (0..$digit | par-each {|d| extend ($places - 1) $d ($total + ($power | get $d)) $"($chosen)($d)" $power } | flatten)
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

# Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
# next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
# too, and those digits must fit the combination. That drops nearly all of the combinations early.
# A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
# Nu's numbers have at most 64 bits. Every length is a search of its own, so par-each spreads them over the processor's cores.
const PART_LIMIT = 1_000_000_000_000_000
const UNIT = [ # what one of each digit in a part is worth
    100_000_000_000_000 10_000_000_000_000 1_000_000_000_000 100_000_000_000 10_000_000_000
    1_000_000_000 100_000_000 10_000_000 1_000_000 100_000 10_000 1_000 100 10 1
]

# Returns $sum + $times * $power.
def add [sum: list<int>, power: list<int>, times: int]: nothing -> list<int> {
    let d = $sum.3 + $times * $power.3
    let c = $sum.2 + $times * $power.2 + $d // $PART_LIMIT
    let b = $sum.1 + $times * $power.1 + $c // $PART_LIMIT
    [($sum.0 + $times * $power.0 + $b // $PART_LIMIT) ($b mod $PART_LIMIT) ($c mod $PART_LIMIT) ($d mod $PART_LIMIT)]
}

# Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen`
# says how often each digit is among them, and `small` how many of them are `digit` or less.
# Returns the narcissistic sums, with zeros in front. Calls are slow in Nu, so each step is checked before the call, not in it.
def fill-places [
    digit: int, places: int, total: list<int>, fixed: int, seen: list<int>, small: int
    count: list<int>, powers: list<any>, length: int
]: nothing -> list<string> {
    let least = $seen | get $digit
    let power = $powers | get $digit
    let next_digit = $digit - 1
    let next_power = if $digit > 0 { $powers | get $next_digit } else { [0 0 0 0] }
    let first = 60 - $length # the place of the first digit; those before it must stay 0
    mut found = []
    for times in $least..<($places - $small + $least + 1) {
        let left = $places - $times
        let low = add $total $power $times
        let high = add $low $next_power $left
        mut place = $fixed
        mut now_seen = $seen
        mut now_small = $small - $least
        mut fits = true
        while $place < 60 {
            let part = $place // 15
            let unit = $UNIT | get ($place mod 15)
            let digits = ($low | get $part) // $unit
            if $digits != ($high | get $part) // $unit { break }
            let d = $digits mod 10
            if $place < $first {
                if $d != 0 { $fits = false; break }
            } else {
                if $d == 0 and $place == $first and $length > 1 { $fits = false; break }
                let now = ($now_seen | get $d) + 1
                if $d < $digit {
                    $now_small += 1
                    if $now_small > $left { $fits = false; break }
                } else if $now > (if $d == $digit { $times } else { $count | get $d }) {
                    $fits = false
                    break
                }
                $now_seen = $now_seen | update $d $now
            }
            $place += 1
        }
        if not $fits { continue }
        $found ++= if $place == 60 { # the limits are equal, and every digit fits
            [($low | each { fill --alignment right --character "0" --width 15 } | str join)]
        } else {
            fill-places $next_digit $left $low $place $now_seen $now_small ($count | update $digit $times) $powers $length
        }
    }
    $found
}

def by-fitting [max_len: int] {
    let none = 0..9 | each { 0 }
    1..$max_len | par-each {|length|
        let powers = 0..9 | each {|d| 1..$length | reduce --fold [0 0 0 1] {|_, power| add [0 0 0 0] $power $d } }
        fill-places 9 $length [0 0 0 0] 0 $none 0 $none $powers $length
    } | flatten | sort | str replace --regex '^0+(.)' '$1'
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
report "Combinations that still fit" 15 {|n| by-fitting $n }
report "Combinations that still fit" 60 {|n| by-fitting $n }
