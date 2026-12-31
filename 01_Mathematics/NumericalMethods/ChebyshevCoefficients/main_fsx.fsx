// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
open System

let testFunc (x: float) = cos x

let mapper (x: float) (minX: float) (maxX: float) (minTo: float) (maxTo: float) =
    (x - minX) / (maxX - minX) * (maxTo - minTo) + minTo

let chebCoef (func: float -> float) n min max =
    let coef = Array.zeroCreate<float> n
    for i in 0 .. n - 1 do
        // Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        let node = cos (Math.PI * (float i + 0.5) / float n)
        let f = func (mapper node -1.0 1.0 min max) * 2.0 / float n
        for j in 0 .. n - 1 do
            coef[j] <- coef[j] + f * cos (Math.PI * float j * (float i + 0.5) / float n)
    coef

let chebApprox x n min max (coef: float[]) =
    let xMapped = mapper x min max -1.0 1.0
    if n = 0 then 0.0
    elif n = 1 then coef[0] / 2.0
    else
        let mutable p0 = 1.0 // T_0(x)
        let mutable p1 = xMapped // T_1(x)
        let mutable res = coef[0] / 2.0 + coef[1] * p1
        let twoX = 2.0 * xMapped
        for i in 2 .. n - 1 do
            let p2 = twoX * p1 - p0
            res <- res + coef[i] * p2
            p0 <- p1
            p1 <- p2
        res

let n, minV, maxV = 10, 0.0, 1.0
let c = chebCoef testFunc n minV maxV

printfn "Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12"
for i in 0 .. 20 do
    let x = mapper (float i) 0.0 20.0 minV maxV
    let f = testFunc x
    let approx = chebApprox x n minV maxV c
    printfn "\t%.3f \t%.10f \t%.10f \t%s" x f approx (if abs (approx - f) < 1e-12 then "yes" else "no")
