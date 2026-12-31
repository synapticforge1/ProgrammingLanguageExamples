// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
open System
open System.IO
open System.Text

let mutable state = 1L

let nextState () =
    state <- state * 48271L % 2147483647L
    state

let randFloat () = float (nextState ()) / 2147483647.0

let randInt n = int (nextState () % int64 n)

let gauss mean stdv =
    let mutable total = 0L
    for _ in 1 .. 12 do
        total <- total + nextState ()
    mean + stdv * (float total / 2147483647.0 - 6.0)

let toGrid v = floor (v * 16.0 + 0.5) / 16.0

[<Struct>]
type R2 = { X: float; Y: float }

[<Struct>]
type R2C = { P: R2; C: int } // C: cluster number

let hypot x y = sqrt (x * x + y * y)

/// The index of the nearest mean to a given point, and the distance to it.
let nearest (p: R2) (mean: R2[]) =
    let mutable iMin = 0
    let mutable dMin = hypot (p.X - mean[0].X) (p.Y - mean[0].Y)
    for i in 1 .. mean.Length - 1 do
        let d = hypot (p.X - mean[i].X) (p.Y - mean[i].Y)
        if d < dMin then
            dMin <- d
            iMin <- i
    struct (iMin, dMin)

/// The ++ part: generates the initial means for the k-means algorithm.
let kmppSeeds k (data: R2C[]) =
    let mutable s = [| data[randInt data.Length].P |]
    while s.Length < k do
        let d2 =
            data
            |> Array.map (fun p ->
                let struct (_, dMin) = nearest p.P s
                dMin * dMin)
        let target = randFloat () * Array.fold (+) 0.0 d2
        let mutable j = 0
        let mutable sum = d2[0]
        while sum < target do
            j <- j + 1
            sum <- sum + d2[j]
        s <- Array.append s [| data[j].P |]
    s

/// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
let centroids k (data: R2C[]) =
    let x = Array.zeroCreate<float> k
    let y = Array.zeroCreate<float> k
    let len = Array.zeroCreate<int> k
    for p in data do
        x[p.C] <- x[p.C] + p.P.X
        y[p.C] <- y[p.C] + p.P.Y
        len[p.C] <- len[p.C] + 1
    let mean =
        Array.init k (fun i ->
            let n = float (max 1 len[i])
            { X = x[i] / n; Y = y[i] / n })
    mean, len

/// Lloyd's algorithm: moves the means until no point changes its cluster.
let kMeans (data: R2C[]) seeds =
    let assign mean =
        data
        |> Array.map (fun p ->
            let struct (iMin, _) = nearest p.P mean
            { p with C = iMin })
    let rec loop (data: R2C[]) assigned =
        let changes = Array.fold2 (fun n (a: R2C) (b: R2C) -> if a.C <> b.C then n + 1 else n) 0 data assigned
        if changes = 0 then assigned
        else loop assigned (assign (fst (centroids (Array.length seeds) assigned)))
    let first = assign seeds
    loop first (assign (fst (centroids (Array.length seeds) first)))

let kmpp k data = kMeans data (kmppSeeds k data)

type ECParam = { K: int; NPoints: int; XBox: int; YBox: int; Stdv: int }

/// k origin points are picked in a box; the data are normally distributed around them.
let genECData ec =
    let orig = Array.zeroCreate<R2> ec.K
    let data = ResizeArray<R2C>()
    for i in 0 .. ec.K - 1 do
        let x = randFloat () * float ec.XBox
        let y = randFloat () * float ec.YBox
        orig[i] <- { X = x; Y = y }
        for _ in 1 .. ec.NPoints / ec.K do
            let px = toGrid (gauss x (float ec.Stdv))
            let py = toGrid (gauss y (float ec.Stdv))
            data.Add { P = { X = px; Y = py }; C = i }
    orig, data.ToArray()

let vis ec (data: R2C[]) (fn: string) =
    let colors = Array.init ec.K (fun _ -> Array.init 3 (fun _ -> randInt 10))
    let width = ec.XBox + 2 * ec.Stdv
    let height = ec.YBox + 2 * ec.Stdv
    let im = Array.create (width * height) [| 9; 9; 9 |]
    for p in data do
        let imx = int (floor p.P.X) + ec.Stdv
        let imy = int (floor (float ec.YBox - p.P.Y)) + ec.Stdv
        if imx >= 0 && imx < width && imy >= 0 && imy < height then
            im[imy * width + imx] <- colors[p.C]
    let out = StringBuilder()
    out.Append($"P3\n{width} {height}\n9\n") |> ignore
    for row in Array.chunkBySize width im do
        out.Append(String.Join(' ', Array.concat row)).Append('\n') |> ignore
    File.WriteAllText(fn, out.ToString())
    let checksum = im |> Array.fold (Array.fold (fun total v -> (total * 31 + v) % 1000003)) 0
    printf $"Wrote {fn}: {width}x{height}, checksum {checksum}\n"

let ec = { K = 6; NPoints = 30000; XBox = 300; YBox = 200; Stdv = 30 }

let origin, data = genECData ec
vis ec data "origin.ppm"
printf "\nData set origins:\n    x      y\n"
for o in origin do
    printf "%5.1f  %5.1f\n" o.X o.Y

let clustered = kmpp ec.K data

printf "\nCluster centroids, mean distance from centroid, number of points:\n"
printf "    x      y  distance  points\n"
let cent, len = centroids ec.K clustered
let dist = Array.zeroCreate<float> ec.K
for p in clustered do
    dist[p.C] <- dist[p.C] + hypot (p.P.X - cent[p.C].X) (p.P.Y - cent[p.C].Y)
for i in 0 .. ec.K - 1 do
    printf "%5.1f  %5.1f  %8.1f  %6d\n" cent[i].X cent[i].Y (dist[i] / float (max 1 len[i])) len[i]
printf "\n"
vis ec clustered "clusters.ppm"
