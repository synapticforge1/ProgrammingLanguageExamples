# Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no fixed-decimals format, so fmt builds the 6-decimal text from the rounded integer x * 10^6.

def eye [n: int] {
    0..<$n | each {|i| 0..<$n | each {|j| if $i == $j { 1.0 } else { 0.0 } } }
}

def matmul [a: list, b: list] {
    let rows = ($a | length)
    let inner = ($b | length)
    let cols = ($b | get 0 | length)
    0..<$rows | each {|i|
        0..<$cols | each {|j|
            0..<$inner | reduce --fold 0.0 {|k, acc| $acc + ($a | get $i | get $k) * ($b | get $k | get $j) }
        }
    }
}

# H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
def make_householder [a: list] {
    let norm = ($a | each {|x| $x * $x } | reduce --fold 0.0 {|it, acc| $acc + $it } | math sqrt)
    let a0 = ($a | get 0)
    let d = $a0 + (if $a0 >= 0.0 { $norm } else { -$norm })
    let v = ($a | each {|x| $x / $d } | update 0 1.0)
    let vv = ($v | each {|x| $x * $x } | reduce --fold 0.0 {|it, acc| $acc + $it })
    let n = ($a | length)
    let beta = 2.0 / $vv
    0..<$n | each {|i|
        0..<$n | each {|j|
            (if $i == $j { 1.0 } else { 0.0 }) - $beta * ($v | get $i) * ($v | get $j)
        }
    }
}

def qr [a0: list] {
    let m = ($a0 | length)
    let n = ($a0 | get 0 | length)
    let iters = if $m == $n { $n - 1 } else { $n }
    mut a = $a0
    mut q = (eye $m)
    for i in 0..<$iters {
        let cur = $a
        let col = ($i..<$m | each {|r| $cur | get $r | get $i })
        let sub = (make_householder $col)
        let h = (0..<$m | each {|r|
            0..<$m | each {|c|
                if $r >= $i and $c >= $i {
                    $sub | get ($r - $i) | get ($c - $i)
                } else if $r == $c { 1.0 } else { 0.0 }
            }
        })
        $q = (matmul $q $h)
        $a = (matmul $h $cur)
    }
    {q: $q, r: $a}
}

def polyfit [x: list, y: list, n: int] {
    let a = ($x | each {|xi|
        0..$n | each {|j| 0..<$j | reduce --fold 1.0 {|_, acc| $acc * $xi } }
    })
    let res = (qr $a)
    let q = $res.q
    let r = $res.r
    let nn = ($r | get 0 | length)
    let rows = ($q | length)
    let qtb = (0..<$nn | each {|i|
        0..<$rows | reduce --fold 0.0 {|k, acc| $acc + ($q | get $k | get $i) * ($y | get $k) }
    })
    mut sol = (0..<$nn | each {|_| 0.0 })
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..($nn - 1) | reverse) {
        let cur = $sol
        let s = (($i + 1)..<$nn | reduce --fold 0.0 {|j, acc| $acc + ($r | get $i | get $j) * ($cur | get $j) })
        $sol = ($sol | update $i ((($qtb | get $i) - $s) / ($r | get $i | get $i)))
    }
    $sol
}

# Python repr of round(x, 6); -0.0 shows as 0.0
def fmt [x: float] {
    let scaled = ($x * 1000000.0 | math round | into int)
    let neg = $scaled < 0
    let u = if $neg { -$scaled } else { $scaled }
    let ip = ($u // 1000000)
    let frac = (($u mod 1000000) | into string | fill --alignment right --character '0' --width 6 | str replace --regex '0+$' '')
    let frac = if ($frac | is-empty) { "0" } else { $frac }
    let sign = if $neg { "-" } else { "" }
    $"($sign)($ip).($frac)"
}

def show_row [row: list] {
    let parts = ($row | each {|v| fmt $v } | str join " ")
    print $"[($parts)]"
}

def show [m: list] {
    for row in $m { show_row $row }
}

let a = [[12.0 -51.0 4.0] [6.0 167.0 -68.0] [-4.0 24.0 -41.0]]
let res = (qr $a)
print "q:"
show $res.q
print "r:"
show $res.r

let x = [0.0 1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0]
let y = [1.0 6.0 17.0 34.0 57.0 86.0 121.0 162.0 209.0 262.0 321.0]
print "\npolyfit:"
show_row (polyfit $x $y 2)
