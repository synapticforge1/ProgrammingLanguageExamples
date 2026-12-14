// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat array; Fortran selects column-major (order='F') storage.
type Matrix = { Data: int[]; Rows: int; Cols: int; Fortran: bool }

let get (m: Matrix) i j =
    m.Data.[if m.Fortran then j * m.Rows + i else i * m.Cols + j]

let formatVec (v: seq<int>) = "[" + (v |> Seq.map string |> String.concat " ") + "]"

let printMatrix (name: string) (m: Matrix) =
    printfn "%s:" name
    for i in 0 .. m.Rows - 1 do
        let row = [ for j in 0 .. m.Cols - 1 -> get m i j ]
        printfn "%s%s%s" (if i = 0 then "[" else " ") (formatVec row) (if i = m.Rows - 1 then "]" else "")
    printfn ""

// a.reshape(-1): row by row (C order)
let reshape (m: Matrix) =
    [ for i in 0 .. m.Rows - 1 do
        for j in 0 .. m.Cols - 1 -> get m i j ]

// a.reshape(-1, order='F'): column by column
let reshapeOrderF (m: Matrix) =
    [ for j in 0 .. m.Cols - 1 do
        for i in 0 .. m.Rows - 1 -> get m i j ]

let a = { Data = [| 1; 2; 3; 4 |]; Rows = 2; Cols = 2; Fortran = false } // stored 1 2 3 4, row-major
let b = { Data = [| 1; 3; 2; 4 |]; Rows = 2; Cols = 2; Fortran = true }  // same values, stored column-major

printMatrix "a" a
printMatrix "b" b
printfn "reshaped a:\n%s\n" (formatVec (reshape a))
printfn "reshaped b:\n%s\n" (formatVec (reshape b))
printfn "reshaped b order a:\n%s" (formatVec (reshapeOrderF b))
