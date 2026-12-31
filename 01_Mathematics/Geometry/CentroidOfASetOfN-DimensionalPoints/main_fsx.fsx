// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let centroid (pts: float[][]) : float[] =
    let n = pts.Length
    let d = pts.[0].Length
    let ctr = Array.zeroCreate<float> d
    for j in 0 .. d - 1 do
        for i in 0 .. n - 1 do
            ctr.[j] <- ctr.[j] + pts.[i].[j]
        ctr.[j] <- ctr.[j] / float n
    ctr

// float ToString() is the shortest round-trip form; ".0" is added to a whole number, like Python's repr
let fmt (x: float) : string =
    let s = x.ToString(CultureInfo.InvariantCulture)
    if s.Contains "." then s else s + ".0"

let braces (v: float[]) : string = "{" + String.Join(", ", v |> Array.map fmt) + "}"

let sets : float[][][] = [|
    [| [| 1.0 |]; [| 2.0 |]; [| 3.0 |] |]
    [| [| 8.0; 2.0 |]; [| 0.0; 0.0 |] |]
    [| [| 5.0; 5.0; 0.0 |]; [| 10.0; 10.0; 0.0 |] |]
    [| [| 1.0; 3.1; 6.5 |]; [| -2.0; -5.0; 3.4 |]; [| -7.0; -4.0; 9.0 |]; [| 2.0; 0.0; 3.0 |] |]
    [| [| 0.0; 0.0; 0.0; 0.0; 1.0 |]; [| 0.0; 0.0; 0.0; 1.0; 0.0 |]; [| 0.0; 0.0; 1.0; 0.0; 0.0 |]; [| 0.0; 1.0; 0.0; 0.0; 0.0 |] |]
|]
for pts in sets do
    printfn "%s" ("{" + String.Join(", ", pts |> Array.map braces) + "} => Centroid: " + braces (centroid pts))
