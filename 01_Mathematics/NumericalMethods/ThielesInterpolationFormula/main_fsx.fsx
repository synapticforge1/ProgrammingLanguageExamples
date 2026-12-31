// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
let thieleInterpolator (x: float[]) (y: float[]) =
    let n = y.Length
    let ρ = Array.init n (fun i -> Array.create (n - i) y[i])
    for i in 0 .. n - 2 do
        ρ[i][1] <- (x[i] - x[i + 1]) / (ρ[i][0] - ρ[i + 1][0])
    for i in 2 .. n - 1 do
        for j in 0 .. n - i - 1 do
            ρ[j][i] <- (x[j] - x[j + i]) / (ρ[j][i - 1] - ρ[j + 1][i - 1]) + ρ[j + 1][i - 2]
    let ρ0 = ρ[0]

    fun xin ->
        let mutable a = 0.0
        for i in n - 1 .. -1 .. 2 do
            a <- (xin - x[i - 1]) / (ρ0[i] - ρ0[i - 2] + a)
        y[0] + (xin - x[0]) / (ρ0[1] + a)

// task 1: build 32 row trig table
let xVal = Array.init 32 (fun i -> float i * 0.05)
let tSin = Array.map sin xVal
let tCos = Array.map cos xVal
let tTan = Array.map tan xVal

// task 2: define inverses
let iSin = thieleInterpolator tSin xVal
let iCos = thieleInterpolator tCos xVal
let iTan = thieleInterpolator tTan xVal

// task 3: demonstrate identities
printfn "%.10f" (6.0 * iSin 0.5)
printfn "%.10f" (3.0 * iCos 0.5)
printfn "%.10f" (4.0 * iTan 1.0)
