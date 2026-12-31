# Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

def matrix-multiply [a: list, b: list] {
    let n = ($a | length)
    mut result = (0..<$n | each {|i| 0..<$n | each {|j| 0.0 } })
    for i in 0..<$n {
        for j in 0..<$n {
            mut s = 0.0
            for k in 0..<$n {
                $s = $s + (($a | get $i | get $k) * ($b | get $k | get $j))
            }
            let sv = $s
            $result = ($result | update $i {|r| $r | update $j $sv })
        }
    }
    $result
}

def pivotize [m: list] {
    let n = ($m | length)
    mut im = (0..<$n | each {|i| 0..<$n | each {|j| if $i == $j { 1.0 } else { 0.0 } } })
    for i in 0..<$n {
        mut max_val = ($m | get $i | get $i)
        mut row = $i
        for j in $i..<$n {
            let v = ($m | get $j | get $i)
            if $v > $max_val {
                $max_val = $v
                $row = $j
            }
        }
        if $i != $row {
            let ri = ($im | get $i)
            let rr = ($im | get $row)
            $im = ($im | update $i $rr | update $row $ri)
        }
    }
    $im
}

def lu-decompose [a: list] {
    let n = ($a | length)
    mut l = (0..<$n | each {|i| 0..<$n | each {|j| 0.0 } })
    mut u = (0..<$n | each {|i| 0..<$n | each {|j| 0.0 } })
    let p = (pivotize $a)
    let a2 = (matrix-multiply $p $a)
    for j in 0..<$n {
        $l = ($l | update $j {|r| $r | update $j 1.0 })
        for i in 0..($j) {
            mut s1 = 0.0
            for k in 0..<$i {
                $s1 = $s1 + (($u | get $k | get $j) * ($l | get $i | get $k))
            }
            let val = (($a2 | get $i | get $j) - $s1)
            $u = ($u | update $i {|r| $r | update $j $val })
        }
        for i in $j..<$n {
            mut s2 = 0.0
            for k in 0..<$j {
                $s2 = $s2 + (($u | get $k | get $j) * ($l | get $i | get $k))
            }
            let val = ((($a2 | get $i | get $j) - $s2) / ($u | get $j | get $j))
            $l = ($l | update $i {|r| $r | update $j $val })
        }
    }
    { l: $l, u: $u, p: $p }
}

# one value fixed to prec decimals and right-aligned to width; the decimal digits come from integer arithmetic
# on round(|x| * 10^prec), so there is no float printing to differ between languages
def fixed [x: float, width: int, prec: int] {
    let scale = (10 ** $prec)
    let r = (($x | math abs) * $scale | math round | into int)
    let neg = if $x < 0 { "-" } else { "" }
    let ip = ($r // $scale)
    let s = if $prec == 0 {
        $"($neg)($ip)"
    } else {
        let fp = ($r mod $scale | into string | fill --alignment right --character '0' --width $prec)
        $"($neg)($ip).($fp)"
    }
    $s | fill --alignment right --width $width
}

# the title, then each row as "[ a  b  c ]"
def print-matrix [title: string, m: list, width: int, prec: int] {
    print $"\n($title)"
    for row in $m {
        let cells = ($row | each {|x| fixed $x $width $prec } | str join "  ")
        print $"[ ($cells) ]"
    }
}

let a1 = [[1.0 3.0 5.0] [2.0 4.0 7.0] [1.0 1.0 0.0]]
let r1 = (lu-decompose $a1)
print "EXAMPLE 1:-"
print-matrix "A:" $a1 1 0
print-matrix "L:" $r1.l 7 5
print-matrix "U:" $r1.u 8 5
print-matrix "P:" $r1.p 1 0

let a2 = [[11.0 9.0 24.0 2.0] [1.0 5.0 2.0 6.0] [3.0 17.0 18.0 1.0] [2.0 5.0 7.0 1.0]]
let r2 = (lu-decompose $a2)
print "\nEXAMPLE 2:-"
print-matrix "A:" $a2 2 0
print-matrix "L:" $r2.l 7 5
print-matrix "U:" $r2.u 8 5
print-matrix "P:" $r2.p 1 0
