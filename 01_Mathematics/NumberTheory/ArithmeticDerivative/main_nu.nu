# Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Nu integers are 64 bits, so a whole-number float up to 2e20 is printed from two halves (high and low 32 bits)
# by repeated division by 10; both halves are exact in a float and the pieces stay below 2^63
def whole [x: float] {
    mut hi = ($x / 4294967296.0 | math floor | into int)
    mut lo = (($x - (($hi | into float) * 4294967296.0)) | into int)
    mut s = ""
    while ($hi > 0) or ($lo > 0) {
        let t = (($hi mod 10) * 4294967296 + $lo)
        $hi = ($hi // 10)
        $lo = ($t // 10)
        $s = $"($t mod 10)($s)"
    }
    if $s == "" { "0" } else { $s }
}

def prime_factors [n0: int] {
    mut n = $n0
    mut factors = []
    if $n < 2 { return $factors }
    let inc = [4 2 4 2 4 6 2 6]
    while ($n mod 2) == 0 {
        $factors = ($factors | append 2)
        $n = ($n // 2)
    }
    while ($n mod 3) == 0 {
        $factors = ($factors | append 3)
        $n = ($n // 3)
    }
    while ($n mod 5) == 0 {
        $factors = ($factors | append 5)
        $n = ($n // 5)
    }
    mut k = 7
    mut i = 0
    while ($k * $k) <= $n {
        if ($n mod $k) == 0 {
            $factors = ($factors | append $k)
            $n = ($n // $k)
        } else {
            $k = $k + ($inc | get $i)
            $i = (($i + 1) mod 8)
        }
    }
    if $n > 1 { $factors = ($factors | append $n) }
    $factors
}

def D [n: float] {
    if $n < 0.0 { return (0.0 - (D (0.0 - $n))) }
    if $n < 2.0 { return 0.0 }
    mut factors = []
    if $n < 1e19 {
        $factors = (prime_factors ($n | into int))
    } else {
        let g = ($n / 100.0 | into int)
        $factors = ((prime_factors $g) | append [2 2 5 5])
    }
    let length = ($factors | length)
    if $length == 1 { return 1.0 }
    if $length == 2 { return ((($factors | get 0) + ($factors | get 1)) | into float) }
    let first = ($factors | get 0 | into float)
    let d = ($n / $first)
    (D $d) * $first + $d
}

mut line = ""
for n in -99..100 {
    $line = $line + (D ($n | into float) | into int | into string | fill --alignment right --width 4) + " "
    if (($n + 99 + 1) mod 10) == 0 {
        print $line
        $line = ""
    }
}
print ""
mut pow = 1.0
for m in 1..20 {
    $pow = $pow * 10.0
    let label = ($m | into string | fill --alignment right --width 2)
    print ("D(10^" + $label + ") / 7 = " + (whole ((D $pow) / 7.0)))
}
