// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_rs.rs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sumBelowMainDiagonal (matrix: int[][]) =
    let mutable sum = 0
    for row in 1 .. matrix.Length - 1 do
        for col in 0 .. row - 1 do
            sum <- sum + matrix.[row].[col]
    sum

let matrix =
    [| [| 1; 3; 7; 8; 10 |]
       [| 2; 4; 16; 14; 4 |]
       [| 3; 1; 9; 18; 11 |]
       [| 12; 14; 17; 18; 20 |]
       [| 7; 1; 3; 9; 5 |] |]

printfn "%d" (sumBelowMainDiagonal matrix)
