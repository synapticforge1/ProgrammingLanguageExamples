// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
open System
open System.Diagnostics
open System.Globalization
open System.Numerics
open System.Runtime.InteropServices

// n rows of n + 1 whole numbers from -1000 to 1000, one row after another. The answers are 1, 2, ... 10, 1, 2, ...
let equations n =
    let numbers = Array.zeroCreate (n * (n + 1))
    let mutable seed = 1L
    for i in 0 .. n - 1 do
        let mutable total = 0L
        for j in 0 .. n - 1 do
            seed <- seed * 48271L % 2147483647L
            let number = seed % 2001L - 1000L
            numbers[i * (n + 1) + j] <- float number
            total <- total + number * int64 (j % 10 + 1)
        numbers[i * (n + 1) + n] <- float total
    numbers

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
let pivot (a: float[]) n k from =
    let w = n + 1
    let mutable best = k
    for i in k + 1 .. n - 1 do
        if abs a[i * w + k] > abs a[best * w + k] then best <- i
    if best <> k then
        for j in from .. w - 1 do
            let t = a[k * w + j]
            a[k * w + j] <- a[best * w + j]
            a[best * w + j] <- t

// Finds the answers from the last one to the first.
let answers (a: float[]) n =
    let x = Array.zeroCreate n
    for i in n - 1 .. -1 .. 0 do
        let row = i * (n + 1)
        let mutable rest = a[row + n]
        for j in i + 1 .. n - 1 do
            rest <- rest - a[row + j] * x[j]
        x[i] <- rest / a[row + i]
    x

// Clears one column at a time.
let rowByRow (a: float[]) n =
    let w = n + 1
    for k in 0 .. n - 1 do
        pivot a n k k
        for i in k + 1 .. n - 1 do
            let factor = a[i * w + k] / a[k * w + k]
            for j in k + 1 .. n do
                a[i * w + j] <- a[i * w + j] - factor * a[k * w + j]

// Reads a vector from place i on, without a bounds check: with a check for each of the nine rows, `eightColumns` took 1.7
// times as long.
let inline load (numbers: byref<float>) (i: int) = Vector.LoadUnsafe(&numbers, unativeint i)

// Takes factor * the row that starts at `top` from the row that starts at `row`, for the columns from..until-1. `inline` puts it
// in the long loop that calls it, which .NET improves while it runs.
let inline subtract (a: float[]) row top (factor: float) from until =
    let numbers = &MemoryMarshal.GetArrayDataReference a
    let width = Vector<float>.Count
    let mutable j = from
    while j + width <= until do
        (load &numbers (row + j) - factor * load &numbers (top + j)).StoreUnsafe(&numbers, unativeint (row + j))
        j <- j + width
    while j < until do
        a[row + j] <- a[row + j] - factor * a[top + j]
        j <- j + 1

// Takes eight rows from one, each times its factor, from column `from` on. The eight rows lie one after another, w numbers
// apart. A vector holds as many numbers as the processor can work on at once.
let inline subtractEight (a: float[]) row first w from =
    let numbers = &MemoryMarshal.GetArrayDataReference a
    let width = Vector<float>.Count
    let t = first * w
    let f = row + first
    let f0, f1, f2, f3 = Vector<float>(a[f]), Vector<float>(a[f + 1]), Vector<float>(a[f + 2]), Vector<float>(a[f + 3])
    let f4, f5, f6, f7 = Vector<float>(a[f + 4]), Vector<float>(a[f + 5]), Vector<float>(a[f + 6]), Vector<float>(a[f + 7])
    let mutable j = from
    while j + width <= w do
        let sum =
            load &numbers (row + j)
            - f0 * load &numbers (t + j) - f1 * load &numbers (t + w + j)
            - f2 * load &numbers (t + 2 * w + j) - f3 * load &numbers (t + 3 * w + j)
            - f4 * load &numbers (t + 4 * w + j) - f5 * load &numbers (t + 5 * w + j)
            - f6 * load &numbers (t + 6 * w + j) - f7 * load &numbers (t + 7 * w + j)
        sum.StoreUnsafe(&numbers, unativeint (row + j))
        j <- j + width
    while j < w do
        for m in 0 .. 7 do
            a[row + j] <- a[row + j] - a[f + m] * a[t + m * w + j]
        j <- j + 1

// Clears eight columns at a time.
let eightColumns (a: float[]) n =
    let w = n + 1
    for first in 0 .. 8 .. n - 1 do
        let last = min (first + 8) n
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for k in first .. last - 1 do
            pivot a n k first
            for i in k + 1 .. n - 1 do
                let factor = a[i * w + k] / a[k * w + k]
                a[i * w + k] <- factor
                for j in k + 1 .. last - 1 do
                    a[i * w + j] <- a[i * w + j] - factor * a[k * w + j]
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for i in first + 1 .. last - 1 do
            for k in first .. i - 1 do
                subtract a (i * w) (k * w) a[i * w + k] last w
        for i in last .. n - 1 do
            subtractEight a (i * w) first w last

let fixedPoint (digits: int) (x: float) = x.ToString("F" + string digits, CultureInfo.InvariantCulture)

let report name n (eliminate: float[] -> int -> unit) =
    let a = equations n
    let watch = Stopwatch.StartNew()
    eliminate a n
    let x = answers a n
    let ms = watch.Elapsed.TotalMilliseconds
    let mutable total = 0.0
    let mutable worst = 0.0
    for i in 0 .. n - 1 do
        total <- total + x[i]
        worst <- max worst (abs (x[i] - float (i % 10 + 1)))
    let verdict = if worst < 1e-9 then "below" else "NOT below"
    Console.WriteLine $"{name}, {n} equations: sum of the answers = {fixedPoint 6 total}, largest error {verdict} 0.000000001"
    Console.Error.WriteLine $"{name}, {n} equations: {fixedPoint 3 ms} ms"

report "Row by row" 500 rowByRow
report "Fastest form" 500 eightColumns
