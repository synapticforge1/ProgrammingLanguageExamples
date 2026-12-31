// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no "%g" that drops trailing zeros, so fmtG writes C's "%g" (6 significant digits) by hand for the values here.
open System
open System.Globalization

type Complex = { Re: float; Im: float }

let conjugate (c: Complex) = { Re = c.Re; Im = -c.Im }
let plus (a: Complex) (b: Complex) = { Re = a.Re + b.Re; Im = a.Im + b.Im }
let times (a: Complex) (b: Complex) =
    { Re = a.Re * b.Re - a.Im * b.Im; Im = a.Re * b.Im + a.Im * b.Re }

let fmtG (x: float) (plusSign: bool) : string =
    let sign = if Double.IsNegative x then "-" elif plusSign then "+" else ""
    let a = abs x
    if a = 0.0 then sign + "0"
    else
        let mutable t = a
        let mutable e = 0
        while t >= 10.0 do
            t <- t / 10.0
            e <- e + 1
        while t < 1.0 do
            t <- t * 10.0
            e <- e - 1
        let mutable body = a.ToString("F" + string (max 0 (5 - e)), CultureInfo.InvariantCulture)
        if body.Contains "." then body <- body.TrimEnd('0').TrimEnd('.')
        sign + body

let yn (b: bool) = if b then "True" else "False"

let conjugateTranspose (m: Complex[][]) : Complex[][] =
    Array.init m.[0].Length (fun i -> Array.init m.Length (fun j -> conjugate m.[j].[i]))

let mmul (ma: Complex[][]) (mb: Complex[][]) : Complex[][] =
    Array.init ma.Length (fun i ->
        Array.init mb.[0].Length (fun j ->
            let mutable sum = { Re = 0.0; Im = 0.0 }
            for k in 0 .. mb.Length - 1 do
                sum <- plus sum (times ma.[i].[k] mb.[k].[j])
            sum))

let mi (size: int) : Complex[][] =
    Array.init size (fun i -> Array.init size (fun j -> { Re = (if i = j then 1.0 else 0.0); Im = 0.0 }))

let allNearSame (v: Complex[]) (eps: float) =
    v |> Array.skip 1 |> Array.forall (fun c -> abs (v.[0].Re - c.Re) < eps && abs (v.[0].Im - c.Im) < eps)

let isEqual (matrices: Complex[][][]) =
    let eps = 1e-14
    if not (matrices |> Array.forall (fun m -> m.Length = matrices.[0].Length)) then false
    elif not (matrices |> Array.forall (fun m -> m.[0].Length = matrices.[0].[0].Length)) then false
    else
        seq { for s in 0 .. matrices.[0].Length - 1 do
                for t in 0 .. matrices.[0].[0].Length - 1 -> (s, t) }
        |> Seq.forall (fun (s, t) -> allNearSame (matrices |> Array.map (fun m -> m.[s].[t])) eps)

let isHermitian m ct = isEqual [| m; ct |]
let isNormal m ct = isEqual [| mmul m ct; mmul ct m |]
let isUnitary m ct =
    let mct = mmul m ct
    let ctm = mmul ct m
    isEqual [| mct; ctm; mi mct.Length |]

let printm (comment: string) (m: Complex[][]) =
    printfn "%s" comment
    let fields = m |> Array.map (Array.map (fun c -> fmtG c.Re false + fmtG c.Im true + "j"))
    let width = fields |> Array.collect id |> Array.map String.length |> Array.max
    for row in fields do
        printfn "%s" (String.Join(", ", row |> Array.map (fun f -> f.PadLeft width)))

let c re im = { Re = re; Im = im }
let x = sqrt 2.0 / 2.0

let matrices =
    [| [| [| c 3.0 0.0; c 2.0 1.0 |]
          [| c 2.0 -1.0; c 1.0 0.0 |] |]
       [| [| c 1.0 0.0; c 1.0 0.0; c 0.0 0.0 |]
          [| c 0.0 0.0; c 1.0 0.0; c 1.0 0.0 |]
          [| c 1.0 0.0; c 0.0 0.0; c 1.0 0.0 |] |]
       [| [| c x 0.0; c x 0.0; c 0.0 0.0 |]
          [| c 0.0 -x; c 0.0 x; c 0.0 0.0 |]
          [| c 0.0 0.0; c 0.0 0.0; c 0.0 1.0 |] |] |]

for matrix in matrices do
    printfn ""
    printm "Matrix:" matrix
    let ct = conjugateTranspose matrix
    printm "Its conjugate transpose:" ct
    printfn "Hermitian? %s." (yn (isHermitian matrix ct))
    printfn "Normal?    %s." (yn (isNormal matrix ct))
    printfn "Unitary?   %s." (yn (isUnitary matrix ct))
