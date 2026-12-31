# Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no complex type, so a complex number is a record with re and im.

const pi = 3.141592653589793

def cadd [a: record, b: record] { {re: ($a.re + $b.re), im: ($a.im + $b.im)} }
def csub [a: record, b: record] { {re: ($a.re - $b.re), im: ($a.im - $b.im)} }
def cmul [a: record, b: record] {
    {re: ($a.re * $b.re - $a.im * $b.im), im: ($a.re * $b.im + $a.im * $b.re)}
}
def cabs [a: record] { $a.re * $a.re + $a.im * $a.im | math sqrt }
# e^(i * angle)
def expi [angle: float] { {re: ($angle | math cos), im: ($angle | math sin)} }

def fft [x: list] {
    let n = ($x | length)
    if $n <= 1 { return $x }
    let half = $n // 2
    let even = (fft (0..<$half | each {|i| $x | get (2 * $i) }))
    let odd = (fft (0..<$half | each {|i| $x | get (2 * $i + 1) }))
    let t = (0..<$half | each {|k| cmul (expi (-2.0 * $pi * $k / $n)) ($odd | get $k) })
    let left = (0..<$half | each {|k| cadd ($even | get $k) ($t | get $k) })
    let right = (0..<$half | each {|k| csub ($even | get $k) ($t | get $k) })
    $left ++ $right
}

let x = ([1.0 1.0 1.0 1.0 0.0 0.0 0.0 0.0] | each {|v| {re: $v, im: 0.0} })
print (fft $x | each {|f| cabs $f | into string --decimals 3 } | str join " ")
