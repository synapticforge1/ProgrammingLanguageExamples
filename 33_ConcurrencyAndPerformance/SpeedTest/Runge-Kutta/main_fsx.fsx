// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
open System
open System.Diagnostics
open System.Globalization
open System.Numerics

let endTime = 10.0

let slope t y = t * sqrt y

// The textbook form: works for any slope function and keeps every point.
let general (f: float -> float -> float) steps =
    let h = endTime / float steps
    let ys = Array.zeroCreate (steps + 1)
    ys[0] <- 1.0
    for i in 0 .. steps - 1 do
        let t, y = float i * h, ys[i]
        let k1 = h * f t y
        let k2 = h * f (t + h / 2.0) (y + k1 / 2.0)
        let k3 = h * f (t + h / 2.0) (y + k2 / 2.0)
        let k4 = h * f (t + h) (y + k3)
        ys[i + 1] <- y + (k1 + 2.0 * k2 + 2.0 * k3 + k4) / 6.0
    ys[steps]

// The same method with the slope written into the loop, and only the last point kept. .NET starts with
// quick, simple code and improves a loop while it runs. `inline` puts this loop inside the one that calls it, so that one long
// loop is improved once; as a separate function it took 1.5 times as long in `oneByOne`.
let inline writtenOut start steps =
    let h = endTime / float steps
    let half, sixth = h / 2.0, h / 6.0
    let mutable y = start
    for i in 0 .. steps - 1 do
        let t = float i * h
        let mid = t + half
        let a = t * sqrt y
        let b = mid * sqrt (y + half * a)
        let c = mid * sqrt (y + half * b)
        let d = (t + h) * sqrt (y + h * c)
        y <- y + sixth * (a + 2.0 * (b + c) + d)
    y

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
let extrapolation (f: float -> float -> float) steps =
    let h = endTime / float steps
    let table = Array.zeroCreate 7
    let mutable y = 1.0
    for i in 0 .. steps - 1 do
        let t = float i * h
        let first = f t y
        for k in 0 .. 6 do
            let parts = 2 * (k + 1)
            let part = h / float parts
            let mutable before = y
            let mutable now = y + part * first
            for s in 1 .. parts - 1 do
                let next = before + 2.0 * part * f (t + float s * part) now
                before <- now
                now <- next
            table[k] <- (before + now + part * f (t + h) now) / 2.0
            for j in k - 1 .. -1 .. 0 do
                let ratio = float parts / float (2 * (j + 1))
                table[j] <- table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1.0)
        y <- table[0]
    y

// Finishes one start value before it begins the next.
let oneByOne (ys: float[]) steps =
    for i in 0 .. ys.Length - 1 do
        ys[i] <- writtenOut ys[i] steps

// Takes every start value one step further, then does the next step. The values do not depend on each other, so a vector holds
// as many of them as the processor can work on at once.
let sideBySide (ys: float[]) steps =
    let h = endTime / float steps
    let half, sixth = h / 2.0, h / 6.0
    let width = Vector<float>.Count
    let inVectors = ys.Length - ys.Length % width
    for step in 0 .. steps - 1 do
        let t = float step * h
        let mid, last = t + half, t + h
        let mutable i = 0
        while i < inVectors do
            let y = Vector<float>(ys, i)
            let a = t * Vector.SquareRoot y
            let b = mid * Vector.SquareRoot(y + half * a)
            let c = mid * Vector.SquareRoot(y + half * b)
            let d = last * Vector.SquareRoot(y + h * c)
            (y + sixth * (a + 2.0 * (b + c) + d)).CopyTo(ys, i)
            i <- i + width
        for i in inVectors .. ys.Length - 1 do
            let y = ys[i]
            let a = t * sqrt y
            let b = mid * sqrt (y + half * a)
            let c = mid * sqrt (y + half * b)
            let d = last * sqrt (y + h * c)
            ys[i] <- y + sixth * (a + 2.0 * (b + c) + d)

let fixedPoint (digits: int) (x: float) = x.ToString("F" + string digits, CultureInfo.InvariantCulture)

let reportOne name steps (solve: int -> float) =
    let watch = Stopwatch.StartNew()
    let y = solve steps
    let ms = watch.Elapsed.TotalMilliseconds
    // Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    let units = int ((y - 676.0) * float (1L <<< 43))
    Console.WriteLine $"One start value, {name}, {steps} steps: y(10) = {fixedPoint 6 y}, off by {units} units in the last place"
    Console.Error.WriteLine $"One start value, {name}, {steps} steps: {fixedPoint 3 ms} ms"

let reportMany name steps (solve: float[] -> int -> unit) =
    let ys = Array.init 1000 (fun i -> 1.0 + float i / 100.0)
    let watch = Stopwatch.StartNew()
    solve ys steps
    let ms = watch.Elapsed.TotalMilliseconds
    let mutable total = 0.0
    for y in ys do
        total <- total + y
    Console.WriteLine $"{ys.Length} start values, {name}, {steps} steps: sum of y(10) = {fixedPoint 6 total}"
    Console.Error.WriteLine $"{ys.Length} start values, {name}, {steps} steps: {fixedPoint 3 ms} ms"

reportOne "general" 1000000 (general slope)
reportOne "written out" 1000000 (writtenOut 1.0)
reportOne "extrapolation" 10 (extrapolation slope)
reportMany "one by one" 1000 oneByOne
reportMany "side by side" 1000 sideBySide
