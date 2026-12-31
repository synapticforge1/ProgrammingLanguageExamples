# Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# "%9.5f": scale by 100000, round, split into whole and fraction digits, pad to 9 on the left
def fmt5 [x: float] {
    let n = (($x | math abs) * 100000.0 | math round | into int)
    let ip = ($n // 100000)
    let fp = ($n mod 100000 | into string | fill --alignment right --character '0' --width 5)
    let sign = (if $x < 0 { '-' } else { '' })
    $"($sign)($ip).($fp)" | fill --alignment right --width 9
}

def print_matrix [a: list<list<float>>] {
    for row in $a {
        print ($row | each {|x| fmt5 $x } | str join ', ')
    }
}

def cholesky [a: list<list<float>>] {
    let n = ($a | length)
    mut ret = (0..<$n | each {|_| (0..<$n | each {|_| 0.0 }) })
    for r in 0..<$n {
        for c in 0..$r {
            mut s = 0.0
            if $c == $r {
                for i in 0..<$c {
                    let v = ($ret | get $c | get $i)
                    $s = $s + $v * $v
                }
                let d = ($a | get $c | get $c) - $s
                $ret = ($ret | update $c {|row| $row | update $c ($d | math sqrt) })
            } else {
                for i in 0..<$c {
                    $s = $s + ($ret | get $r | get $i) * ($ret | get $c | get $i)
                }
                let d = (($a | get $r | get $c) - $s) / ($ret | get $c | get $c)
                $ret = ($ret | update $r {|row| $row | update $c $d })
            }
        }
    }
    $ret
}

let test1 = [[25.0 15.0 -5.0] [15.0 18.0 0.0] [-5.0 0.0 11.0]]
let test2 = [[18.0 22.0 54.0 42.0] [22.0 70.0 86.0 62.0] [54.0 86.0 174.0 134.0] [42.0 62.0 134.0 106.0]]

let chol1 = (cholesky $test1)
let chol2 = (cholesky $test2)

print "Test 1: "
print_matrix $test1
print ""
print "Lower Cholesky 1: "
print_matrix $chol1
print ""
print "Test 2: "
print_matrix $test2
print ""
print "Lower Cholesky 2: "
print_matrix $chol2
