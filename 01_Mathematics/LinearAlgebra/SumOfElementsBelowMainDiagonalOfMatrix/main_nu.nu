# Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sum-below-main-diagonal [matrix: list<list<int>>] {
    mut total = 0
    for row in 1..<($matrix | length) {
        for col in 0..<$row {
            $total = $total + ($matrix | get $row | get $col)
        }
    }
    $total
}

let matrix = [
    [1 3 7 8 10]
    [2 4 16 14 4]
    [3 1 9 18 11]
    [12 14 17 18 20]
    [7 1 3 9 5]
]
print (sum-below-main-diagonal $matrix)
