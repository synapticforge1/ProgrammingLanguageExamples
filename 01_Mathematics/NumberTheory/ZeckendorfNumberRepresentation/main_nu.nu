# Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
# Transliterated from main_py.py (Rosetta Code has no Nushell solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sequence_down_from_n [n: int] {
    mut memo = [1 2]
    mut seq = []
    loop {
        $memo = ($memo | append ($memo | math sum))
        let s = $memo.0
        $memo = ($memo | skip 1)
        $seq = ($seq | append $s)
        if $s >= $n { break }
    }
    $seq | reverse
}

def zeckendorf [n: int] {
    if $n == 0 { return [0] }
    let seq = sequence_down_from_n $n
    mut digits = []
    mut nleft = $n
    for s in $seq {
        if $s <= $nleft {
            $digits = ($digits | append 1)
            $nleft -= $s
        } else {
            $digits = ($digits | append 0)
        }
    }
    if $nleft != 0 { error make {msg: "Check all of n is accounted for"} }
    if ($digits | zip $seq | each {|p| $p.0 * $p.1 } | math sum) != $n { error make {msg: "Assert digits are correct"} }
    # Remove any zeroes padding L.H.S.
    $digits | skip while {|d| $d == 0 }
}

let n = 20
print $"Fibonacci digit multipliers: [(sequence_down_from_n $n | str join ', ')]"
for i in 0..$n {
    let digits = zeckendorf $i | str join
    print $"($i | fill -a right -w 3): ($digits | fill -a right -w 8)"
}
