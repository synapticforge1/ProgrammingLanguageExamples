# Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def ack [m: int, n: int]: nothing -> int {
    if $m == 0 {
        $n + 1
    } else if $n == 0 {
        ack ($m - 1) 1
    } else {
        ack ($m - 1) (ack $m ($n - 1))
    }
}

for m in 0..4 {
    for n in 0..<(5 - $m) {
        print $"A\(($m), ($n)\) = (ack $m $n)"
    }
}
