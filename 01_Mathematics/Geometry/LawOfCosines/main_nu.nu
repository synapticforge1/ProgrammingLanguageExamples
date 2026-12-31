# Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu runs about 700 thousand loop steps a second, so the extra credit (50 million (a, b) pairs for sides up to 10000) cannot
# be searched as the other languages do: it counts the same triples through the Eisenstein parametrisation instead.
# A 60 degree pair (x, y), x < y, matches the 120 degree pair (x, y - x) (x*x + x*d + d*d = c*c), and every primitive
# 120 degree pair is (m*m - n*n, n*(2*m + n)) for coprime m > n (divided by 3 when m - n is a multiple of 3), found twice
# (once as (x, d), once as (d, x)); each primitive pair with sum s gives floor(max / s) triples.

def gcd [a: int, b: int] {
    mut x = $a
    mut y = $b
    while $y != 0 {
        let t = $x mod $y
        $x = $y
        $y = $t
    }
    $x
}

# one sortable number per sorted triple (every side is below 10000)
def key [a: int, b: int, c: int] {
    let t = ([$a $b $c] | sort)
    (($t | get 0) * 10000 + ($t | get 1)) * 10000 + ($t | get 2)
}

# The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first, as keys.
def triples [n: int, coeff: int] {
    mut found = []
    for a in 1..$n {
        for b in 1..$a {
            let c2 = $a * $a + $b * $b + $coeff * $a * $b
            let c = ($c2 | into float | math sqrt | math round | into int)
            if $c <= $n and $c * $c == $c2 {
                $found = ($found | append (key $a $b $c))
            }
        }
    }
    $found | sort
}

def show [k: int] {
    let t = ($k // 100000000)
    let u = ($k // 10000 mod 10000)
    let v = ($k mod 10000)
    $"\(($t), ($u), ($v)\)"
}

# 60 degree triples for sides 1..n, not all equal, counted from the primitive 120 degree pairs
def extra [n: int] {
    mut total = 0
    mut m = 2
    while ($m * ($m + 2)) <= (3 * $n) {
        for q in 1..<$m {
            if (gcd $m $q) == 1 {
                mut s = $m * ($m + 2 * $q)
                if (($m - $q) mod 3) == 0 { $s = $s // 3 }
                if $s <= $n { $total = $total + ($n // $s) }
            }
        }
        $m = $m + 1
    }
    $total
}

print "Integer triangular triples for sides 1..13:"
for p in [[90 0] [60 (-1)] [120 1]] {
    let t = (triples 13 ($p | get 1))
    let angle = ($p | get 0 | into string | fill -a right -w 3)
    print $"  ($angle) degrees has ($t | length) solutions:"
    print $"    [($t | each {|k| show $k} | str join ', ')]"
}
print $"Extra credit: (extra 10000)"
