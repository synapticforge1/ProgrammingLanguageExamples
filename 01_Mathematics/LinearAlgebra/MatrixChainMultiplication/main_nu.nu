# Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
def aux [n: int, k: int] {
    if $n == 1 {
        [($k | into string)]
    } else if $n == 2 {
        [$"[($k), ($k + 1)]"]
    } else {
        mut r = []
        for i in 1..<$n {
            for u in (aux $i $k) {
                for v in (aux ($n - $i) ($k + $i)) {
                    $r = ($r | append $"[($u), ($v)]")
                }
            }
        }
        $r
    }
}

def order [s: list, i: int, j: int] {
    if $i == $j {
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ" | split chars | get $i
    } else {
        let k = ($s | get $i | get $j)
        "(" + (order $s $i $k) + (order $s ($k + 1) $j) + ")"
    }
}

def main [] {
    for u in (aux 4 0) { print $u }
    print ""
    let lists = [
        [5 6 3 1]
        [1 5 25 30 100 70 2 1 100 250 1 1000 2]
        [1000 1 500 12 1 700 2500 3 2 5 14 10]
    ]
    for dims in $lists {
        let n = ($dims | length) - 1
        mut m = (0..<$n | each {|_| (0..<$n | each {|_| 0})})
        mut s = (0..<$n | each {|_| (0..<$n | each {|_| 0})})
        for len in 1..<$n {
            for i in 0..<($n - $len) {
                let j = $i + $len
                mut best = 2147483647
                mut bk = 0
                for k in $i..<$j {
                    let cost = ($m | get $i | get $k) + ($m | get ($k + 1) | get $j) + ($dims | get $i) * ($dims | get ($k + 1)) * ($dims | get ($j + 1))
                    if $cost < $best {
                        $best = $cost
                        $bk = $k
                    }
                }
                let b = $best
                let bsplit = $bk
                $m = ($m | update $i {|row| $row | update $j $b})
                $s = ($s | update $i {|row| $row | update $j $bsplit})
            }
        }
        print $"Dims  : [($dims | each {|x| $x | into string} | str join ', ')]"
        print $"Order : (order $s 0 ($n - 1))"
        print $"Cost  : ($m | get 0 | get ($n - 1))"
        print ""
    }
}
