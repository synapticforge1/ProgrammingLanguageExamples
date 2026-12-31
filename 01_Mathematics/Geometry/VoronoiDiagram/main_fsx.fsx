// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
open System.IO
open System.Text

let W, H, N = 60, 60, 12
let mutable state = 1L

let nextValue (limit: int) : int =
    state <- state * 48271L % 2147483647L
    int (state % int64 limit)

let nx = Array.zeroCreate<int> N
let ny = Array.zeroCreate<int> N
let nr = Array.zeroCreate<int> N
let ng = Array.zeroCreate<int> N
let nb = Array.zeroCreate<int> N
for i in 0 .. N - 1 do
    nx.[i] <- nextValue W
    ny.[i] <- nextValue H
    nr.[i] <- nextValue 256
    ng.[i] <- nextValue 256
    nb.[i] <- nextValue 256

let sb = StringBuilder()
sb.Append(sprintf "P3\n%d %d\n255\n" W H) |> ignore
for y in 0 .. H - 1 do
    for x in 0 .. W - 1 do
        let mutable dmin = (nx.[0] - x) * (nx.[0] - x) + (ny.[0] - y) * (ny.[0] - y)
        let mutable j = 0
        for i in 1 .. N - 1 do
            let d = (nx.[i] - x) * (nx.[i] - x) + (ny.[i] - y) * (ny.[i] - y)
            if d < dmin then
                dmin <- d
                j <- i
        if x > 0 then sb.Append(' ') |> ignore
        sb.Append(sprintf "%d %d %d" nr.[j] ng.[j] nb.[j]) |> ignore
    sb.Append('\n') |> ignore
File.WriteAllText("voronoi.ppm", sb.ToString(), UTF8Encoding(false))
printfn "Wrote voronoi.ppm with %d sites" N
