// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let simpson38 (f: float -> float) a b n =
    let h = (b - a) / float n
    let h1 = h / 3.0
    let mutable sum = f a + f b
    for j in 3 * n - 1 .. -1 .. 1 do
        sum <- sum + (if j % 3 = 0 then 2.0 else 3.0) * f (a + h1 * float j)
    h * sum / 8.0

// Lanczos approximation of the gamma function
let rec specialFunctionGamma z =
    let p =
        [ 676.5203681218851; -1259.1392167224028; 771.32342877765313; -176.61502916214059
          12.507343278686905; -0.13857109526572012; 9.9843695780195716e-6; 1.5056327351493116e-7 ]
    if z < 0.5 then
        Math.PI / (sin (Math.PI * z) * specialFunctionGamma (1.0 - z))
    else
        let z = z - 1.0
        let mutable x = 0.99999999999980993
        p |> List.iteri (fun i pi -> x <- x + pi / (z + float i + 1.0))
        let t = z + float p.Length - 0.5
        sqrt (2.0 * Math.PI) * t ** (z + 0.5) * exp -t * x

let gammaIncQ a x =
    let aa1 = a - 1.0
    let f t = t ** aa1 * exp -t
    let h = 1.5e-2 // approximate integration step size
    // this cuts off the tail of the integration to speed things up
    let mutable y = aa1
    while f y * (x - y) > 2e-8 && y < x do
        y <- y + 0.4
    if y > x then y <- x
    1.0 - simpson38 f 0.0 y (int (y / h)) / specialFunctionGamma a

let chi2Ud (ds: int list) =
    let expected = List.averageBy float ds
    let sum = ds |> List.sumBy (fun d -> (float d - expected) * (float d - expected))
    sum / expected

let chi2P dof distance = gammaIncQ (0.5 * float dof) (0.5 * distance)

let sigLevel = 0.05

let uTest (dset: int list) =
    printfn "Data set: [%s]" (dset |> List.map string |> String.concat ", ")
    let dof = dset.Length - 1
    let dist = chi2Ud dset
    printfn "dof: %d distance: %.4f" dof dist
    let p = chi2P dof dist
    printfn "probability: %.4f" p
    printfn "uniform?  %s" (if p > sigLevel then "Yes" else "No")

for dset in [ [ 199809; 200665; 199607; 200270; 199649 ]
              [ 522573; 244456; 139979; 71531; 21461 ] ] do
    uTest dset
