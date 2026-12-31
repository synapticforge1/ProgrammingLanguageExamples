# Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A matrix is a list of rows (lists of floats); the matrices print like main_py.py (whole numbers after rounding).

def madd [a: list, b: list] {
    $a | enumerate | each {|r|
        let brow = ($b | get $r.index)
        $r.item | enumerate | each {|c| $c.item + ($brow | get $c.index) }
    }
}

def msub [a: list, b: list] {
    $a | enumerate | each {|r|
        let brow = ($b | get $r.index)
        $r.item | enumerate | each {|c| $c.item - ($brow | get $c.index) }
    }
}

# naive multiplication
def mmul [a: list, b: list] {
    let n = ($b | length)
    let m = ($b | first | length)
    $a | each {|row|
        mut out = []
        for j in 0..<$m {
            mut sum = 0.0
            for k in 0..<$n {
                $sum = $sum + (($row | get $k) * ($b | get $k | get $j))
            }
            $out = ($out | append $sum)
        }
        $out
    }
}

# the quarter of a square matrix starting at row r0, column c0 with side h
def quarter [m: list, r0: int, c0: int, h: int] {
    $m | skip $r0 | first $h | each {|row| $row | skip $c0 | first $h }
}

# [[x1 x2] [x3 x4]] as one matrix
def block [q1: list, q2: list, q3: list, q4: list] {
    let top = ($q1 | enumerate | each {|r| $r.item | append ($q2 | get $r.index) })
    let bottom = ($q3 | enumerate | each {|r| $r.item | append ($q4 | get $r.index) })
    $top | append $bottom
}

def strassen [a: list, b: list] {
    let n = ($a | length)
    if $n != ($a | first | length) or $n != ($b | length) {
        error make {msg: "matrices must be square and of the same shape"}
    }
    if $n == 0 or ($n | bits and ($n - 1)) != 0 {
        error make {msg: "shape must be a power of 2"}
    }
    if $n == 1 {
        return (mmul $a $b)
    }
    let p = ($n // 2)

    let a11 = (quarter $a 0 0 $p)
    let a12 = (quarter $a 0 $p $p)
    let a21 = (quarter $a $p 0 $p)
    let a22 = (quarter $a $p $p $p)
    let b11 = (quarter $b 0 0 $p)
    let b12 = (quarter $b 0 $p $p)
    let b21 = (quarter $b $p 0 $p)
    let b22 = (quarter $b $p $p $p)

    let m1 = (strassen (madd $a11 $a22) (madd $b11 $b22))
    let m2 = (strassen (madd $a21 $a22) $b11)
    let m3 = (strassen $a11 (msub $b12 $b22))
    let m4 = (strassen $a22 (msub $b21 $b11))
    let m5 = (strassen (madd $a11 $a12) $b22)
    let m6 = (strassen (msub $a21 $a11) (madd $b11 $b12))
    let m7 = (strassen (msub $a12 $a22) (madd $b21 $b22))

    let c11 = (madd (msub (madd $m1 $m4) $m5) $m7)
    let c12 = (madd $m3 $m5)
    let c21 = (madd $m2 $m4)
    let c22 = (madd (madd (msub $m1 $m2) $m3) $m6)

    block $c11 $c12 $c21 $c22
}

# Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
def show [m: list] {
    let rows = ($m | each {|row|
        let cells = ($row | each {|x| $x | math round | into int | into string })
        "[" + ($cells | str join ", ") + "]"
    })
    "[" + ($rows | str join ", ") + "]"
}

let a = [[1.0 2.0] [3.0 4.0]]
let b = [[5.0 6.0] [7.0 8.0]]
let c = [[1.0 1.0 1.0 1.0] [2.0 4.0 8.0 16.0] [3.0 9.0 27.0 81.0] [4.0 16.0 64.0 256.0]]
let d = [
    [4.0 -3.0 (4.0 / 3.0) (-1.0 / 4.0)]
    [(-13.0 / 3.0) (19.0 / 4.0) (-7.0 / 3.0) (11.0 / 24.0)]
    [(3.0 / 2.0) -2.0 (7.0 / 6.0) (-1.0 / 4.0)]
    [(-1.0 / 6.0) (1.0 / 4.0) (-1.0 / 6.0) (1.0 / 24.0)]
]
let e = [[1.0 2.0 3.0 4.0] [5.0 6.0 7.0 8.0] [9.0 10.0 11.0 12.0] [13.0 14.0 15.0 16.0]]
let f = [[1.0 0.0 0.0 0.0] [0.0 1.0 0.0 0.0] [0.0 0.0 1.0 0.0] [0.0 0.0 0.0 1.0]]

print "Naive matrix multiplication:"
print $"  a * b = (show (mmul $a $b))"
print $"  c * d = (show (mmul $c $d))"
print $"  e * f = (show (mmul $e $f))"
print "Strassen's matrix multiplication:"
print $"  a * b = (show (strassen $a $b))"
print $"  c * d = (show (strassen $c $d))"
print $"  e * f = (show (strassen $e $f))"
