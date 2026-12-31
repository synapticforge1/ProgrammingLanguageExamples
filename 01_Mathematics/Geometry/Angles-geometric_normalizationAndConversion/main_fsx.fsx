// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let normalize (angle: float) (n: float) =
    let mutable a = angle
    while a <= -n do a <- a + n
    while a >= n do a <- a - n
    a

let normalizeDeg a = normalize a 360.0
let normalizeGrad a = normalize a 400.0
let normalizeMil a = normalize a 6400.0
let normalizeRad a = normalize a (2.0 * Math.PI)
let degToGrad (a: float) = a * 10.0 / 9.0
let degToMil (a: float) = a * 160.0 / 9.0
let degToRad (a: float) = a * Math.PI / 180.0
let gradToDeg (a: float) = a * 9.0 / 10.0
let gradToMil (a: float) = a * 16.0
let gradToRad (a: float) = a * Math.PI / 200.0
let milToDeg (a: float) = a * 9.0 / 160.0
let milToGrad (a: float) = a / 16.0
let milToRad (a: float) = a * Math.PI / 3200.0
let radToDeg (a: float) = a * 180.0 / Math.PI
let radToGrad (a: float) = a * 200.0 / Math.PI
let radToMil (a: float) = a * 3200.0 / Math.PI
let identity (a: float) = a

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
let fmt (x: float) =
    let a = abs x
    let p = a * 10000.0
    let c = 134217729.0 * a
    let ah = c - (c - a)
    let al = a - ah
    let e = (ah * 10000.0 - p) + al * 10000.0
    let r = floor p
    let t = (p - r) - 0.5
    let mutable n = int64 r
    if t > 0.0 || (t = 0.0 && e > 0.0) then n <- n + 1L
    elif t = 0.0 && e = 0.0 && n % 2L = 1L then n <- n + 1L
    let frac = (sprintf "%04d" (n % 10000L)).TrimEnd('0')
    let frac = if frac.Length = 0 then "0" else frac
    sprintf "%s%d.%s" (if x < 0.0 then "-" else "") (n / 10000L) frac

let pad (s: string) = s.PadRight 16

let names = [| "Degrees"; "Gradians"; "Mils"; "Radians" |]
let normal = [| normalizeDeg; normalizeGrad; normalizeMil; normalizeRad |]
let convert =
    [| [| identity; degToGrad; degToMil; degToRad |]
       [| gradToDeg; identity; gradToMil; gradToRad |]
       [| milToDeg; milToGrad; identity; milToRad |]
       [| radToDeg; radToGrad; radToMil; identity |] |]

printfn "%s" (pad "Angle" + pad "Normalized" + pad "Unit" + pad "Degrees" + pad "Gradians" + pad "Mils" + "Radians")
for angle in [| -2.0; -1.0; 0.0; 1.0; 2.0; 6.2831853; 16.0; 57.2957795; 359.0; 399.0; 6399.0; 1000000.0 |] do
    for i in 0 .. 3 do
        let n = normal.[i] angle
        printfn "%s" (pad (fmt angle) + pad (fmt n) + pad names.[i] + pad (fmt (convert.[i].[0] n)) + pad (fmt (convert.[i].[1] n))
                      + pad (fmt (convert.[i].[2] n)) + fmt (convert.[i].[3] n))
