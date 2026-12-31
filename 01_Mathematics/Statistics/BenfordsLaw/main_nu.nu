# Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no big integer, so the numbers are kept exactly in limbs of 18 decimal digits, lowest limb first.
const BASE = 1_000_000_000_000_000_000

# a + b, where b has at least as many limbs as a
def add [a: list<int>, b: list<int>] {
    mut sum = []
    mut carry = 0
    for limb in ($b | enumerate) {
        let s = $limb.item + ($a | get -o $limb.index | default 0) + $carry
        $sum = ($sum | append ($s mod $BASE))
        $carry = $s // $BASE
    }
    if $carry > 0 { $sum | append $carry } else { $sum }
}

def generate-fibonacci [n: int] {
    mut fib = [[1] [1]]
    mut a = [1]
    mut b = [1]
    for _ in 3..$n {
        let next = (add $a $b)
        $a = $b
        $b = $next
        $fib = ($fib | append [$next])
    }
    $fib
}

def pad [] { into string | fill --alignment left --width 12 }

let numbers = (generate-fibonacci 1000)

# the first digit of a number is the first digit of its highest limb
let digits = ($numbers | each {|number| $number | last | into string | str substring 0..0 | into int })

print $"('digit' | pad)('actual' | pad)('expected' | pad)"
for i in 1..9 {
    let actual = ($digits | where $it == $i | length) / ($numbers | length)
    let expected = (1 + 1 / $i | math log 10)
    print $"($i | pad)($actual | into string --decimals 6 | pad)($expected | into string --decimals 6 | pad)"
}
