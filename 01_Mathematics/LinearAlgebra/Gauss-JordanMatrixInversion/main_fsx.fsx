// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// reduced row echelon form, in place
let toReducedRowEchelonForm (m: float[][]) =
    let rowCount = m.Length
    let colCount = m.[0].Length
    let mutable lead = 0
    let mutable r = 0
    let mutable fin = false
    while not fin && r < rowCount do
        if colCount <= lead then fin <- true
        else
            let mutable i = r
            while not fin && m.[i].[lead] = 0.0 do
                i <- i + 1
                if rowCount = i then
                    i <- r
                    lead <- lead + 1
                    if colCount = lead then fin <- true
            if not fin then
                let tmp = m.[i]
                m.[i] <- m.[r]
                m.[r] <- tmp
                let div = m.[r].[lead]
                if div <> 0.0 then
                    for j in 0 .. colCount - 1 do m.[r].[j] <- m.[r].[j] / div
                for k in 0 .. rowCount - 1 do
                    if k <> r then
                        let mult = m.[k].[lead]
                        for j in 0 .. colCount - 1 do
                            m.[k].[j] <- m.[k].[j] - m.[r].[j] * mult
                lead <- lead + 1
                r <- r + 1

let inverse (m: float[][]) =
    let n = m.Length
    // augment by identity matrix to the right
    let aug = Array.init n (fun i -> Array.init (2 * n) (fun j -> if j < n then m.[i].[j] elif j - n = i then 1.0 else 0.0))
    toReducedRowEchelonForm aug
    Array.init n (fun i -> Array.sub aug.[i] n n)

let printf (m: float[][]) (title: string) =
    Console.OutputEncoding <- Text.UTF8Encoding(false)
    printfn "%s" title
    printfn ""
    let n = m.Length
    for r in 0 .. n - 1 do
        let vals = m.[r] |> Array.map (fun v -> v.ToString("F6", CultureInfo.InvariantCulture).PadLeft(10)) |> String.concat " "
        printfn "%s" ((if r = 0 then "[[" else " [") + vals + (if r = n - 1 then "]]" else "]"))
    printfn ""

let a = [| [| 1.0; 2.0; 3.0 |]; [| 4.0; 1.0; 6.0 |]; [| 7.0; 8.0; 9.0 |] |]
printf (inverse a) "Inverse of A is :"

let b = [| [| 2.0; -1.0; 0.0 |]; [| -1.0; 2.0; -1.0 |]; [| 0.0; -1.0; 2.0 |] |]
printf (inverse b) "Inverse of B is :"
