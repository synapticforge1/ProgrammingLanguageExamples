// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let transpose (m: int[][]) : int[][] =
    if m.Length = 0 || m.[0].Length = 0 then [||]
    else
        [| for col in 0 .. m.[0].Length - 1 -> [| for row in 0 .. m.Length - 1 -> m.[row].[col] |] |]

let printMatrix (label: string) (matrix: int[][]) =
    printfn "%s:" label
    if matrix.Length = 0 then
        printfn "  []"
    else
        for row in matrix do
            printfn "  [%s]" (System.String.Join(", ", row))
        printfn ""

let lls = [| [| 1; 2; 3 |]; [| 4; 5; 6 |]; [| 7; 8; 9 |] |]
printMatrix "Original" lls
printMatrix "Transposed" (transpose lls)
