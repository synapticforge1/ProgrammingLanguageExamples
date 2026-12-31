# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no mutable state inside a recursive command, so narc2 takes the running digit-power sum (the Python's dsum[pos]) and the digit
# counts as arguments and returns the numbers found, instead of filling the arrays dsum and count and a results list.

# the Python's check_perm: the digits of the sum must not outnumber the counts, and there must be len of them
def check-perm [sum: int, count: list<int>, len: int]: nothing -> list<int> {
    let digits = ($sum | into string | split chars | each {|c| $c | into int })
    if ($digits | length) != $len { return [] }
    let ok = (0..9 | each {|c| ($digits | where {|x| $x == $c } | length) <= ($count | get $c) } | all {|b| $b })
    if $ok { [$sum] } else { [] }
}

def narc2 [pos: int, start: int, sum: int, count: list<int>, power: list<int>, len: int]: nothing -> list<int> {
    if $pos == 0 {
        return (check-perm $sum $count $len)
    }
    mut res: list<int> = []
    mut d = $start
    loop {
        let nsum = $sum + ($power | get $d)
        let ncount = ($count | update $d (($count | get $d) + 1))
        $res = ($res | append (narc2 ($pos - 1) $d $nsum $ncount $power $len))
        if $d == 0 { break }
        $d -= 1
    }
    $res
}

def show [n: int] {
    let power = (0..9 | each {|i| $i ** $n })
    let found = (narc2 $n 9 0 (0..9 | each {|_| 0 }) $power $n | sort)
    let nums = ($found | each {|r| $"($r) " } | str join "")
    print $"length ($n): ($nums)"
}

for i in 1..8 {
    show $i
}
