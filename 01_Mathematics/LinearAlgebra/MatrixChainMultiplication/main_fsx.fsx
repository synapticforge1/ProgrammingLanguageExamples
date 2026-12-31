// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
let rec aux (n: int) (k: int) : string list =
    if n = 1 then [ string k ]
    elif n = 2 then [ sprintf "[%d, %d]" k (k + 1) ]
    else
        [ for i in 1 .. n - 1 do
            for u in aux i k do
                for v in aux (n - i) (k + i) do
                    yield sprintf "[%s, %s]" u v ]

let rec order (s: int[,]) (i: int) (j: int) : string =
    if i = j then string (char (i + 65))
    else "(" + order s i s.[i, j] + order s (s.[i, j] + 1) j + ")"

for u in aux 4 0 do
    printfn "%s" u
printfn ""

let lists = [ [| 5; 6; 3; 1 |]
              [| 1; 5; 25; 30; 100; 70; 2; 1; 100; 250; 1; 1000; 2 |]
              [| 1000; 1; 500; 12; 1; 700; 2500; 3; 2; 5; 14; 10 |] ]
for dims in lists do
    let n = dims.Length - 1
    let m = Array2D.zeroCreate<int> n n
    let s = Array2D.zeroCreate<int> n n
    for len in 1 .. n - 1 do
        for i in 0 .. n - len - 1 do
            let j = i + len
            m.[i, j] <- Int32.MaxValue
            for k in i .. j - 1 do
                let cost = m.[i, k] + m.[k + 1, j] + dims.[i] * dims.[k + 1] * dims.[j + 1]
                if cost < m.[i, j] then
                    m.[i, j] <- cost
                    s.[i, j] <- k
    printfn "Dims  : [%s]" (String.Join(", ", dims))
    printfn "Order : %s" (order s 0 (n - 1))
    printfn "Cost  : %d" m.[0, n - 1]
    printfn ""
