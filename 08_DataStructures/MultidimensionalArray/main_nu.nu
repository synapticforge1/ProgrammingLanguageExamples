# Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A 2-D array kept in one flat list; $fortran selects column-major (order='F') storage.
def cell [m: record, i: int, j: int] {
    let k = if $m.fortran { $j * $m.rows + $i } else { $i * $m.cols + $j }
    $m.data | get $k
}

def format-vec [v: list<int>] { "[" + ($v | each { into string } | str join ' ') + "]" }

def print-matrix [name: string, m: record] {
    print $"($name):"
    for i in 0..<$m.rows {
        let row = (0..<$m.cols | each { |j| cell $m $i $j })
        let open = if $i == 0 { "[" } else { " " }
        let close = if $i == ($m.rows - 1) { "]" } else { "" }
        print ($open + (format-vec $row) + $close)
    }
    print ""
}

# a.reshape(-1): row by row (C order)
def reshape [m: record] {
    0..<$m.rows | each { |i| 0..<$m.cols | each { |j| cell $m $i $j } } | flatten
}

# a.reshape(-1, order='F'): column by column
def reshape-order-f [m: record] {
    0..<$m.cols | each { |j| 0..<$m.rows | each { |i| cell $m $i $j } } | flatten
}

let a = {data: [1 2 3 4], rows: 2, cols: 2, fortran: false}  # stored 1 2 3 4, row-major
let b = {data: [1 3 2 4], rows: 2, cols: 2, fortran: true}   # same values, stored column-major

print-matrix "a" $a
print-matrix "b" $b
print $"reshaped a:\n((format-vec (reshape $a)))\n"
print $"reshaped b:\n((format-vec (reshape $b)))\n"
print $"reshaped b order a:\n((format-vec (reshape-order-f $b)))"
