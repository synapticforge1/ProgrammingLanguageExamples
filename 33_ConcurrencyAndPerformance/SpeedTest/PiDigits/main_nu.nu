# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
# whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
# The results go to stdout, the times to stderr.
# Nu has no large whole numbers, so they are written out here as lists of words from 0 to 9,999,999, the lowest first. Each step of the
# interpreter costs much more than the calculation in it, so multiplying and dividing handle eight words in each step.

const BILLION = 1_000_000_000
const BASE = 10_000_000
const ZEROS = [0 0 0 0 0 0 0]

# Adds 1 to the last digit or group of a list. One that is already at its largest value becomes 0, and the one before it gets the 1.
def add-one [largest: int]: list<int> -> list<int> {
    let full = $in | reverse | take while {|group| $group == $largest } | length
    let rest = $in | drop $full
    [...($rest | drop 1) (($rest | last) + 1) ...(if $full > 0 { 1..$full | each { 0 } } else { [] })]
}

# The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
# all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit of
# pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
def one-digit-at-a-time [n: int] {
    let places = ($n + 10) * 10 // 3 + 10
    let last = $places - 1
    # The places are in the order of the work, so the first one is last.
    mut rest = 1..$places | each { 2 }
    mut digits = []
    for _ in 1..($n + 10) {
        let pass = $rest | enumerate | generate {|place, carry = 0|
            let i = $last - $place.index
            let number = $place.item * 10 + $carry
            if $i == 0 { {out: $number} } else { {out: ($number mod (2 * $i + 1)), next: ($number // (2 * $i + 1) * $i)} }
        }
        let number = $pass | last
        $rest = [...($pass | drop 1) ($number mod 10)]
        # A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        $digits = if $number >= 100 { [...($digits | add-one 9) 0] } else { [...$digits ($number // 10)] }
    }
    $digits | first $n | str join
}

# The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
# leave out the last 30 places of the one before. The last group is a spare one.
def nine-digits-at-a-time [n: int] {
    let passes = ($n + 7) // 9 + 1
    mut rest = 1..($passes * 30 + 9) | each { 2 }
    mut groups = []
    for done in 0..<$passes {
        let last = ($passes - $done) * 30 + 9
        let pass = $rest | append 0 | enumerate | generate {|place, carry = 0|
            let i = $last - $place.index
            let number = $place.item * $BILLION + $carry
            if $i == 0 { {out: $carry} } else { {out: ($number mod (2 * $i + 1)), next: ($number // (2 * $i + 1) * $i)} }
        }
        $rest = $pass | drop 1 | skip 30
        let group = $pass | last
        $groups = if $done == 0 {
            [($group + 2 * $BILLION)] # the first group is 3141592653
        } else if $group >= $BILLION {
            [...($groups | add-one ($BILLION - 1)) ($group - $BILLION)]
        } else {
            [...$groups $group]
        }
    }
    $groups | each {|group| $group | fill --alignment right --character '0' --width 9 } | str join | str substring 0..<$n
}

# Makes a number of sums that may be too large for one word, or below 0: every word passes what is too much on to the next one.
def carry []: list<int> -> list<int> {
    let words = [...$in 0 0 0] | generate {|sum, carry = 0|
        let all = $sum + $carry
        {out: ($all mod $BASE), next: ($all // $BASE)}
    }
    let zeros = $words | reverse | take while {|word| $word == 0 } | length
    $words | drop $zeros
}

# a * b. `windows` holds the eight words of a that meet the eight words of a part of b in each place of the result.
def mul [a: list<int>, b: list<int>] {
    let windows = [...$ZEROS ...$a ...$ZEROS] | window 8
    let start = 1..($windows | length) | each { 0 }
    let parts = [...$b ...$ZEROS] | chunks 8 | where ($it | length) == 8 | append [[]]
    $parts | generate {|f, sums = []|
        if ($f | is-empty) { {out: $sums} } else {
            let f0 = $f.0; let f1 = $f.1; let f2 = $f.2; let f3 = $f.3
            let f4 = $f.4; let f5 = $f.5; let f6 = $f.6; let f7 = $f.7
            let sums = if ($sums | is-empty) { $start } else { $sums }
            let next = $sums | zip $windows | each {|p|
                let w = $p.1
                $p.0 + $f0 * $w.7 + $f1 * $w.6 + $f2 * $w.5 + $f3 * $w.4 + $f4 * $w.3 + $f5 * $w.2 + $f6 * $w.1 + $f7 * $w.0
            }
            {out: ($next | first 8), next: [...($next | skip 8) 0 ...$ZEROS]}
        }
    } | flatten | carry
}

# a + b * sign, where a is the longer one.
def add [a: list<int>, b: list<int>, sign: int] {
    let words = $b | length
    [...($a | first $words | zip $b | each {|p| $p.0 + $p.1 * $sign }) ...($a | skip $words)] | carry
}

def small [value: int] { [$value] | carry }

# Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
# have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
# The signs of the terms alternate, so t is negative when a is odd; this leaves that sign out.
def add-terms [a: int, b: int]: nothing -> record {
    if $b - $a == 1 {
        let p = if $a == 0 { [1] } else { small ((6 * $a - 5) * (2 * $a - 1) * (6 * $a - 1)) }
        let q = if $a == 0 { [1] } else { mul (small 10939058860032000) (small ($a * $a * $a)) }
        {p: $p, q: $q, t: (mul (small (545140134 * $a + 13591409)) $p)}
    } else {
        let middle = ($a + $b) // 2
        let left = add-terms $a $middle
        let right = add-terms $middle $b
        let sign = if ($middle - $a) mod 2 == 0 { 1 } else { -1 }
        {
            p: (mul $left.p $right.p)
            q: (mul $left.q $right.q)
            t: (add (mul $left.t $right.q) (mul $left.p $right.t) $sign)
        }
    }
}

# a / b as the whole part and `words` words after the point, for an a that is less than 9,999,999 times b. This is long division from the
# top: every pass finds eight words of the result from the first words alone, and then subtracts eight times b from the rest at once.
# The sums are not passed on in between, so a word of the result can be a little too high or too low; `carry` sets that right.
def divide [a: list<int>, b: list<int>, words: int] {
    let b = [...($b | reverse) ...(1..($words + 20) | each { 0 })] | first ($words + 20)
    let windows = $b | window 8 | skip 1
    let top = $b.0 * 1.0 + $b.1 / $BASE + $b.2 / $BASE / $BASE
    let head = $b | first 11
    let a = $a | reverse
    1..($words // 8 + 1) | generate {|_, rest = []|
        let rest = if ($rest | is-empty) { $a } else { $rest }
        mut first = $rest | first 11
        mut q = []
        for _ in 0..7 {
            let word = ($first.0 + $first.1 / $BASE + $first.2 / $BASE / $BASE) / $top | math floor
            let next = $first | zip $head | each {|p| $p.0 - $p.1 * $word }
            $q = [...$q $word]
            $first = [($next.0 * $BASE + $next.1) ...($next | skip 2)]
        }
        let q0 = $q.0; let q1 = $q.1; let q2 = $q.2; let q3 = $q.3; let q4 = $q.4; let q5 = $q.5; let q6 = $q.6; let q7 = $q.7
        let next = $rest | skip 8 | zip $windows | each {|p|
            let w = $p.1
            $p.0 - $q0 * $w.7 - $q1 * $w.6 - $q2 * $w.5 - $q3 * $w.4 - $q4 * $w.3 - $q5 * $w.2 - $q6 * $w.1 - $q7 * $w.0
        }
        {out: $q, next: [$first.0 ...($next | skip 1)]}
    } | flatten
}

# Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum. The fraction x / y is very close to sqrt(10005)
# when x * x - 10005 * y * y = 1, as for 4001 / 40. Each step doubles the number of correct digits.
def all-at-once [n: int] {
    let sum = add-terms 0 ($n // 14 + 2)
    mut x = [4001]
    mut y = [40]
    mut exact = 7
    while $exact < $n + 10 {
        $y = mul $x $y | each {|word| 2 * $word } | carry
        $x = mul $x $x | each {|word| 2 * $word }
        $x = [($x.0 - 1) ...($x | skip 1)] | carry
        $exact = 2 * $exact
    }
    let a = mul (mul $sum.q $x) (small 426880)
    let b = mul $sum.t $y
    let words = ($n - 1) // 7 + 3
    # Both numbers start at the same place, so the first word of the longer one holds two.
    let a = if ($a | length) > ($b | length) { [...($a | drop 2) (($a | last) * $BASE + ($a | drop 1 | last))] } else { $a }
    let pi = divide [...(1..($words + 20) | each { 0 }) ...$a] $b $words | reverse | carry | reverse
    let digits = $pi | skip 1 | each {|word| $word | fill --alignment right --character '0' --width 7 } | str join
    $"($pi.0)($digits)" | str substring 0..<$n
}

def report [name: string, n: int, pi_digits: closure] {
    let start = date now
    let digits = do $pi_digits $n
    let ms = ((date now) - $start) / 1ms
    let sum = $digits | split chars | into int | math sum
    print $"($name), ($n) digits: ends in ($digits | str substring ($n - 10)..), sum of the digits = ($sum)"
    print --stderr $"($name), ($n) digits: ($ms) ms"
}

report "One digit at a time" 1000 {|n| one-digit-at-a-time $n }
report "Nine digits at a time" 1000 {|n| nine-digits-at-a-time $n }
report "All at once" 1000 {|n| all-at-once $n }
report "All at once" 10000 {|n| all-at-once $n }
