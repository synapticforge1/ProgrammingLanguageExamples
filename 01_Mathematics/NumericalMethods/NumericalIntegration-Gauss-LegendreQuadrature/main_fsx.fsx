// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// lcoef.[n].[i]: coefficient of x^i in the Legendre polynomial of degree n
let legeCoef N =
    let lcoef = Array.init (N + 1) (fun _ -> Array.zeroCreate<float> (N + 1))
    lcoef.[0].[0] <- 1.0
    lcoef.[1].[1] <- 1.0
    for n in 2 .. N do
        let d = float n
        lcoef.[n].[0] <- -(d - 1.0) * lcoef.[n - 2].[0] / d
        for i in 1 .. n do
            lcoef.[n].[i] <- ((2.0 * d - 1.0) * lcoef.[n - 1].[i - 1] - (d - 1.0) * lcoef.[n - 2].[i]) / d
    lcoef

// Horner's rule, from the highest power down
let legeEval (coef: float[]) x = Array.foldBack (fun c s -> s * x + c) coef 0.0

let legeDiff (lcoef: float[][]) n x =
    float n * (x * legeEval lcoef.[n] x - legeEval lcoef.[n - 1] x) / (x * x - 1.0)

// one (root, weight) pair per node
let legeRoots N =
    let lcoef = legeCoef N
    // Note (64-bit floats): waiting for x = x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the recursion.
    let rec newton x =
        let x1 = x - legeEval lcoef.[N] x / legeDiff lcoef N x
        if abs (x1 - x) > 1e-14 then newton x1 else x1
    [ for i in 1 .. N do
        let x = newton (cos (Math.PI * (float i - 0.25) / (float N + 0.5)))
        let d = legeDiff lcoef N x
        x, 2.0 / ((1.0 - x * x) * d * d) ]

let legeInte f a b N =
    let c1 = (b - a) / 2.0
    let c2 = (b + a) / 2.0
    c1 * (legeRoots N |> List.sumBy (fun (root, weight) -> weight * f (c1 * root + c2)))

for n in 3 .. 9 do
    // G10: 10 significant digits without trailing zeros
    Console.WriteLine(string n + "   " + (legeInte exp -3.0 3.0 n).ToString("G10", CultureInfo.InvariantCulture))
