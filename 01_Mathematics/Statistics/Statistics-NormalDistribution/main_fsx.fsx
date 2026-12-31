// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in .NET (System.Random is uniform); the MathNet.Numerics package has Normal.
let normalValues mean stddev size =
    let mutable state = 1L
    let uniform () = // never 0
        state <- state * 48271L % 2147483647L
        float state / 2147483647.0
    let data = Array.zeroCreate<float> size
    for i in 0 .. 2 .. size - 1 do
        let r = stddev * sqrt (-2.0 * log (uniform ()))
        let angle = 2.0 * System.Math.PI * uniform ()
        data[i] <- mean + r * cos angle
        if i + 1 < size then data[i + 1] <- mean + r * sin angle
    data

let size = 100000
let data = normalValues 50.0 4.0 size

let mn = Array.average data
let sd = data |> Array.averageBy (fun x -> (x - mn) * (x - mn)) |> sqrt
let minVal = Array.min data
let maxVal = Array.max data
printfn "Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values" mn sd maxVal minVal size

// Histogram calculation
let binCount = 50
let binWidth = (maxVal - minVal) / float binCount
let bins = Array.zeroCreate<int> binCount
for value in data do
    let binIndex = min (int ((value - minVal) / binWidth)) (binCount - 1) // the largest value lies on the last edge
    bins[binIndex] <- bins[binIndex] + 1

printfn "Histogram data:"
bins |> Array.iteri (fun index count ->
    let binStart = minVal + float index * binWidth
    printfn "Bin %d: [%.2f, %.2f] Count: %d" (index + 1) binStart (binStart + binWidth) count)
