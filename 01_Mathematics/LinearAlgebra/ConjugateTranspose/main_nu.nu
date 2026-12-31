# Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no printf, so fmt-g writes C's "%g" (6 significant digits) for the values here: `into string` shows a negative zero as "-0",
# and `math round --precision` keeps 6 significant digits.

def c [re: float, im: float] { {re: $re, im: $im} }

def conj [z] { {re: $z.re, im: ($z.im * -1.0)} }

def cplus [a, b] { {re: ($a.re + $b.re), im: ($a.im + $b.im)} }

def ctimes [a, b] {
    {re: (($a.re * $b.re) - ($a.im * $b.im)), im: (($a.re * $b.im) + ($a.im * $b.re))}
}

def conjugate-transpose [m] {
    let rows = ($m | length)
    let cols = ($m | first | length)
    0..<$cols | each {|i| 0..<$rows | each {|j| conj ($m | get $j | get $i)} }
}

def mmul [ma, mb] {
    let n = ($mb | length)
    0..<($ma | length) | each {|i|
        0..<($mb | first | length) | each {|j|
            0..<$n | reduce --fold (c 0.0 0.0) {|k, sum|
                cplus $sum (ctimes ($ma | get $i | get $k) ($mb | get $k | get $j))
            }
        }
    }
}

def mi [size: int] {
    0..<$size | each {|i| 0..<$size | each {|j| if $i == $j { c 1.0 0.0 } else { c 0.0 0.0 } } }
}

# equal within 1e-14 in each part (main_py.py's isequal for two matrices)
def is-equal [a, b] {
    if ($a | length) != ($b | length) { return false }
    if ($a | first | length) != ($b | first | length) { return false }
    0..<($a | length) | each {|i|
        0..<($a | first | length) | each {|j|
            let x = ($a | get $i | get $j)
            let y = ($b | get $i | get $j)
            (($x.re - $y.re) | math abs) < 1e-14 and (($x.im - $y.im) | math abs) < 1e-14
        } | all {|ok| $ok }
    } | all {|ok| $ok }
}

def is-hermitian [m, ct] { is-equal $m $ct }

def is-normal [m, ct] { is-equal (mmul $m $ct) (mmul $ct $m) }

def is-unitary [m, ct] {
    let mct = (mmul $m $ct)
    let ctm = (mmul $ct $m)
    (is-equal $mct $ctm) and (is-equal $mct (mi ($mct | length)))
}

def yn [b: bool] { if $b { "True" } else { "False" } }

def fmt-g [x: float, plus: bool] {
    let neg = ($x | into string | str starts-with "-")
    let sign = if $neg { "-" } else if $plus { "+" } else { "" }
    let a = ($x | math abs)
    if $a == 0.0 { return $"($sign)0" }
    mut t = $a
    mut e = 0
    while $t >= 10.0 { $t = $t / 10.0; $e += 1 }
    while $t < 1.0 { $t = $t * 10.0; $e -= 1 }
    let d = ([0 (5 - $e)] | math max)
    let body = ($a | math round --precision $d | into string)
    $"($sign)($body)"
}

def printm [comment: string, m] {
    print $comment
    let fields = ($m | each {|row| $row | each {|z| $"(fmt-g $z.re false)(fmt-g $z.im true)j" } })
    let width = ($fields | flatten | each {|f| $f | str length } | math max)
    for row in $fields {
        print ($row | each {|f| $f | fill --alignment right --width $width } | str join ", ")
    }
}

let x = (2.0 | math sqrt) / 2.0
let nx = $x * -1.0
let matrices = [
    [[(c 3.0 0.0) (c 2.0 1.0)]
     [(c 2.0 -1.0) (c 1.0 0.0)]]
    [[(c 1.0 0.0) (c 1.0 0.0) (c 0.0 0.0)]
     [(c 0.0 0.0) (c 1.0 0.0) (c 1.0 0.0)]
     [(c 1.0 0.0) (c 0.0 0.0) (c 1.0 0.0)]]
    [[(c $x 0.0) (c $x 0.0) (c 0.0 0.0)]
     [(c 0.0 $nx) (c 0.0 $x) (c 0.0 0.0)]
     [(c 0.0 0.0) (c 0.0 0.0) (c 0.0 1.0)]]
]

for matrix in $matrices {
    print ""
    printm "Matrix:" $matrix
    let ct = (conjugate-transpose $matrix)
    printm "Its conjugate transpose:" $ct
    print $"Hermitian? (yn (is-hermitian $matrix $ct))."
    print $"Normal?    (yn (is-normal $matrix $ct))."
    print $"Unitary?   (yn (is-unitary $matrix $ct))."
}
