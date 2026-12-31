// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let matrixMul (m1: int list list) (m2: int list list) : int list list =
    let cols = m2.Head.Length
    [ for row in m1 ->
        [ for c in 0 .. cols - 1 -> List.sum [ for k in 0 .. row.Length - 1 -> row.[k] * m2.[k].[c] ] ] ]

let identity (size: int) : int list list =
    [ for i in 0 .. size - 1 -> [ for j in 0 .. size - 1 -> if i = j then 1 else 0 ] ]

let matrixExp (m: int list list) (pow: int) : int list list =
    if pow < 0 then failwith "Only non-negative, integer powers allowed"
    let mutable accumulator = identity m.Length
    for _ in 1 .. pow do
        accumulator <- matrixMul accumulator m
    accumulator

let printTable (data: int list list) =
    for row in data do
        printfn "%s" (String.concat " " [ for cell in row -> (string cell).PadLeft 5 ])

let m = [ [ 3; 2 ]; [ 2; 1 ] ]
for i in 0 .. 10 do
    printfn "\n%d:" i
    printTable (matrixExp m i)
