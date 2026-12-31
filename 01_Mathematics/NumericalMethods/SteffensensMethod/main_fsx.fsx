// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
/// Aitken's extrapolation
let aitken (f: float -> float) p0 =
    let p1 = f p0
    let p2 = f p1
    p0 - (p1 - p0) * (p1 - p0) / (p2 - 2.0 * p1 + p0)

/// Steffensen's method using Aitken; None when the tolerance is not met
let steffensenAitken f pinit tol maxiter =
    let rec loop p0 iter =
        let p = aitken f p0
        if abs (p - p0) <= tol then Some p
        elif iter < maxiter then loop p (iter + 1)
        else None
    loop pinit 1

/// deCasteljau function
let deCasteljau c0 c1 c2 t =
    let s = 1.0 - t
    s * (s * c0 + t * c1) + t * (s * c1 + t * c2)

let xConvexLeftParabola t = deCasteljau 2.0 -8.0 2.0 t
let yConvexRightParabola t = deCasteljau 1.0 2.0 3.0 t
let implicitEquation x y = 5.0 * x * x + y - 5.0

let f t = implicitEquation (xConvexLeftParabola t) (yConvexRightParabola t) + t

let tol = 0.00000001
for i in 0 .. 10 do
    let t0 = float i * 0.1
    printf "t0 = %.1f : " t0
    match steffensenAitken f t0 tol 1000 with
    | None -> printfn "no answer"
    | Some t ->
        let x = xConvexLeftParabola t
        let y = yConvexRightParabola t
        if abs (implicitEquation x y) <= tol then printfn "intersection at (%.10f, %.10f)" x y
        else printfn "spurious solution"
