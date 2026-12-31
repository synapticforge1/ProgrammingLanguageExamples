// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
open System.Globalization

let rk4 (f: float -> float -> float) x0 y0 x1 n =
    let vx = Array.zeroCreate<float> (n + 1)
    let vy = Array.zeroCreate<float> (n + 1)
    let h = (x1 - x0) / float n
    let mutable x = x0
    let mutable y = y0
    vx[0] <- x
    vy[0] <- y

    for i in 1 .. n do
        let k1 = h * f x y
        let k2 = h * f (x + 0.5 * h) (y + 0.5 * k1)
        let k3 = h * f (x + 0.5 * h) (y + 0.5 * k2)
        let k4 = h * f (x + h) (y + k3)
        x <- x0 + float i * h
        y <- y + (k1 + k2 + k2 + k3 + k3 + k4) / 6.0
        vx[i] <- x
        vy[i] <- y
    vx, vy

let f x y = x * sqrt y

let vx, vy = rk4 f 0.0 1.0 10.0 100

for i in 0 .. 10 .. 100 do
    let x, y = vx[i], vy[i]
    let relativeError = y - (4.0 + x * x) ** 2.0 / 16.0
    // Note (.NET): %e writes three exponent digits (e-007), so a custom format asks for two.
    let error = relativeError.ToString("+0.0000e+00;-0.0000e+00", CultureInfo.InvariantCulture)
    printfn "y(%4.1f) =%10.5f (relative error:%12s)" x y error
