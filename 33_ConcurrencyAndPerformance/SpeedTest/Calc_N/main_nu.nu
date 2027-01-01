# Original benchmark from this collection (not a Rosetta Code task): Calc_N
# Transliterated from main_rs.rs.
# par-each spreads the a1 values over the CPU cores. Nu is an interpreter, so n = 600 (about 1e11 loop
# iterations) takes far longer than the compiled languages.
def partial [n: int, a1: int] {
    mut acc = 0
    let r1 = $n - $a1
    mut a2 = $a1
    while $a2 <= ($r1 // 7) {
        let r2 = $r1 - $a2
        let x2 = $a1 bit-xor $a2
        mut a3 = $a2
        while $a3 <= ($r2 // 6) {
            let r3 = $r2 - $a3
            let x3 = $x2 bit-xor $a3
            mut a4 = $a3
            while $a4 <= ($r3 // 5) {
                let r4 = $r3 - $a4
                let x4 = $x3 bit-xor $a4
                mut a5 = $a4
                while $a5 <= ($r4 // 4) {
                    let r5 = $r4 - $a5
                    let x5 = $x4 bit-xor $a5
                    mut a6 = $a5
                    while $a6 <= ($r5 // 3) {
                        let r6 = $r5 - $a6
                        let x6 = $x5 bit-xor $a6
                        mut a7 = $a6
                        while $a7 <= ($r6 // 2) {
                            $acc += $x6 bit-xor $a7 bit-xor ($r6 - $a7)
                            $a7 += 1
                        }
                        $a6 += 1
                    }
                    $a5 += 1
                }
                $a4 += 1
            }
            $a3 += 1
        }
        $a2 += 1
    }
    $acc
}

def calc-n [n: int] {
    let t1 = (date now)
    let max_a1 = $n // 8
    let total = (1..$max_a1 | par-each {|a1| partial $n $a1 } | math sum)
    print $"n = ($n), ans = ($total)"
    let secs = ((((date now) - $t1) / 1sec) | math round --precision 6)
    print -e $"n = ($n), cost = ($secs | into string)s"
}

for n in [100 160 300 400 500 600] {
    calc-n $n
}
