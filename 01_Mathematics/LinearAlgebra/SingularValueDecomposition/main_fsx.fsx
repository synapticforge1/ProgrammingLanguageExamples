// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let rowText (r: float[]) = "[" + String.Join(", ", r |> Array.map fmt) + "]"

let zeros r c : float[][] = Array.init r (fun _ -> Array.zeroCreate c)

// a = u * diag(sigma) * vt
let svd (a: float[][]) =
    let m = a.Length
    let n = a.[0].Length
    let w = a |> Array.map Array.copy
    let v = zeros n n
    for i in 0 .. n - 1 do v.[i].[i] <- 1.0
    let mutable sweep = 0
    let mutable fin = false
    while not fin && sweep < 100 do
        let mutable off = 0.0
        for p in 0 .. n - 2 do
            for q in p + 1 .. n - 1 do
                let mutable alpha = 0.0
                let mutable beta = 0.0
                let mutable gamma = 0.0
                for i in 0 .. m - 1 do
                    alpha <- alpha + w.[i].[p] * w.[i].[p]
                    beta <- beta + w.[i].[q] * w.[i].[q]
                    gamma <- gamma + w.[i].[p] * w.[i].[q]
                off <- Math.Max(off, Math.Abs gamma)
                if not (alpha = 0.0 || beta = 0.0 || Math.Abs gamma <= 1e-14 * Math.Sqrt(alpha * beta)) then
                    let zeta = (beta - alpha) / (2.0 * gamma)
                    let t = Math.CopySign(1.0 / (Math.Abs zeta + Math.Sqrt(1.0 + zeta * zeta)), zeta)
                    let c = 1.0 / Math.Sqrt(1.0 + t * t)
                    let s = c * t
                    for i in 0 .. m - 1 do
                        let wp = w.[i].[p]
                        let wq = w.[i].[q]
                        w.[i].[p] <- c * wp - s * wq
                        w.[i].[q] <- s * wp + c * wq
                    for i in 0 .. n - 1 do
                        let vp = v.[i].[p]
                        let vq = v.[i].[q]
                        v.[i].[p] <- c * vp - s * vq
                        v.[i].[q] <- s * vp + c * vq
        if off < 1e-13 then fin <- true
        sweep <- sweep + 1
    let sg = Array.zeroCreate n
    let uu = zeros m n
    for j in 0 .. n - 1 do
        let mutable norm = 0.0
        for i in 0 .. m - 1 do norm <- norm + w.[i].[j] * w.[i].[j]
        sg.[j] <- Math.Sqrt norm
        if sg.[j] > 0.0 then
            for i in 0 .. m - 1 do uu.[i].[j] <- w.[i].[j] / sg.[j]
    let order = [| 0 .. n - 1 |] |> Array.sortBy (fun j -> -sg.[j])   // stable
    let u = zeros m n
    let vt = zeros n n
    let sigma = Array.zeroCreate n
    for nj in 0 .. n - 1 do
        let oj = order.[nj]
        sigma.[nj] <- sg.[oj]
        for i in 0 .. m - 1 do u.[i].[nj] <- uu.[i].[oj]
        for i in 0 .. n - 1 do vt.[nj].[i] <- v.[i].[oj]
    for j in 0 .. n - 1 do
        let mutable first = 0.0
        let mutable found = false
        for i in 0 .. m - 1 do
            if not found && Math.Abs u.[i].[j] > 1e-9 then
                first <- u.[i].[j]
                found <- true
        if first < 0.0 then
            for i in 0 .. m - 1 do u.[i].[j] <- -u.[i].[j]
            for i in 0 .. n - 1 do vt.[j].[i] <- -vt.[j].[i]
    u, sigma, vt

let data : float[][][] =
    [| [| [| 3.0; 0.0 |]; [| 4.0; 5.0 |] |]
       [| [| 1.0; 2.0 |]; [| 4.0; 5.0 |]; [| 5.0; 3.0 |] |] |]
for idx in 0 .. data.Length - 1 do
    let a = data.[idx]
    let m = a.Length
    let n = a.[0].Length
    let u, sigma, vt = svd a
    if idx > 0 then printfn ""
    printfn "A (%d x %d):" m n
    for r in a do printfn "%s" (rowText r)
    printfn "\nU Factor:"
    for r in u do printfn "%s" (rowText r)
    printfn "\nSingular Values:"
    printfn "%s" (rowText sigma)
    printfn "\nVT Factor:"
    for r in vt do printfn "%s" (rowText r)
    let mutable err = 0.0
    for i in 0 .. m - 1 do
        for j in 0 .. n - 1 do
            let mutable sum = 0.0
            for k in 0 .. n - 1 do sum <- sum + u.[i].[k] * sigma.[k] * vt.[k].[j]
            err <- Math.Max(err, Math.Abs(sum - a.[i].[j]))
    printfn "\nU * Sigma * VT reproduces A: %s" (if err < 1e-12 then "yes" else "no")
