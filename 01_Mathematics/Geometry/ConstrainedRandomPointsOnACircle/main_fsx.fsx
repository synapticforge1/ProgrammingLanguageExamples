// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
open System.IO
open System.Text

let points =
    [| for y in -15 .. 15 do
         for x in -15 .. 15 do
             let r2 = x * x + y * y
             if r2 >= 100 && r2 <= 225 then yield (x, y) |]

let cells = Array.zeroCreate<int> 961
let mutable state = 1L
for _ in 1 .. 100 do
    state <- state * 48271L % 2147483647L
    let (x, y) = points.[int (state % int64 points.Length)]
    cells.[(y + 15) * 31 + (x + 15)] <- 1

let b = StringBuilder("P3\n31 31\n255\n")
for r in 0 .. 30 do
    let row = [| for c in 0 .. 30 -> if cells.[r * 31 + c] = 1 then "255 0 255" else "0 0 0" |]
    b.Append(String.concat " " row).Append('\n') |> ignore
File.WriteAllText("circle.ppm", b.ToString(), UTF8Encoding(false))
printfn "Wrote circle.ppm with %d distinct points" (Array.sum cells)
