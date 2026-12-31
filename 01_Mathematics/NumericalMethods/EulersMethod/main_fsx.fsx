// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let euler (f: float -> float -> float) y0 a b h =
    let mutable t = a
    let mutable y = y0
    while t <= b do
        printfn "%6.3f %6.3f" t y
        t <- t + h
        y <- y + h * f t y

let newtoncooling (_time: float) (temp: float) =
    -0.07 * (temp - 20.0)

euler newtoncooling 100.0 0.0 100.0 10.0
