// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let toReducedRowEchelonForm (M: float[][]) =
    let rowCount = M.Length
    let columnCount = M.[0].Length
    let mutable lead = 0
    let mutable r = 0
    let mutable stop = false
    while not stop && r < rowCount do
        if lead >= columnCount then
            stop <- true
        else
            let mutable i = r
            while not stop && M.[i].[lead] = 0.0 do
                i <- i + 1
                if i = rowCount then
                    i <- r
                    lead <- lead + 1
                    if columnCount = lead then stop <- true
            if not stop then
                let t = M.[i]
                M.[i] <- M.[r]
                M.[r] <- t
                let lv = M.[r].[lead]
                M.[r] <- M.[r] |> Array.map (fun mrx -> mrx / lv)
                for k in 0 .. rowCount - 1 do
                    if k <> r then
                        let lv2 = M.[k].[lead]
                        let pr = M.[r]
                        M.[k] <- M.[k] |> Array.mapi (fun j iv -> iv - lv2 * pr.[j])
                lead <- lead + 1
                r <- r + 1

Console.OutputEncoding <- Text.UTF8Encoding(false)
let mtx = [| [| 1.0; 2.0; -1.0; -4.0 |]; [| 2.0; 3.0; -1.0; -11.0 |]; [| -2.0; 0.0; -3.0; 22.0 |] |]
toReducedRowEchelonForm mtx
for rw in mtx do
    let parts = rw |> Array.map (fun v -> v.ToString("F1", CultureInfo.InvariantCulture))
    printfn "[%s]" (String.Join(", ", parts))
