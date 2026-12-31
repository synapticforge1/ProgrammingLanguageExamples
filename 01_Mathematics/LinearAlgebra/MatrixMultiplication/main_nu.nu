# Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def matrix_multiply [a: list, b: list] {
    $a | each {|row|
        0..<($b.0 | length) | each {|j|
            0..<($row | length) | each {|k| ($row | get $k) * ($b | get $k | get $j) } | math sum
        }
    }
}

def print_matrix [m: list] {
    for row in $m {
        let cells = ($row | each {|val| $val | into string --decimals 2 | fill --alignment right --width 8 })
        print $"[($cells | str join ', ')]"
    }
}

let m1 = [
    [-1.0, 1.0, 4.0]
    [6.0, -4.0, 2.0]
    [-3.0, 5.0, 0.0]
    [3.0, 7.0, -2.0]
]

let m2 = [
    [-1.0, 1.0, 4.0, 8.0]
    [6.0, 9.0, 10.0, 2.0]
    [11.0, -4.0, 5.0, -3.0]
]

print_matrix (matrix_multiply $m1 $m2)
