// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
open System
open System.Globalization
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

// 14 significant digits ("E13" rounds the exact value, ties to even, D74); "R" gives the shortest form; ".0" on a whole number; zero prints as 0.0
let fmt (x: float) =
    if x = 0.0 then "0.0"
    else
        let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
        if s.Contains "." || s.Contains "E" then s else s + ".0"

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
let subdivide (pts: float[][]) (faces: int[][]) =
    let np = pts.Length
    let nf = faces.Length

    // face point: average of the face's points
    let fp = Array.init nf (fun _ -> Array.zeroCreate<float> 3)
    for f in 0 .. nf - 1 do
        for j in 0 .. 2 do
            let mutable s = 0.0
            for k in 0 .. 3 do
                s <- s + pts.[faces.[f].[k]].[j]
            fp.[f].[j] <- s / 4.0

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    let keys = Array.zeroCreate<int> (4 * nf)
    let mutable nk = 0
    for f in 0 .. nf - 1 do
        for k in 0 .. 3 do
            let a = faces.[f].[k]
            let b = faces.[f].[(k + 1) % 4]
            keys.[nk] <- ((min a b) * 1000 + (max a b)) * 1000 + f
            nk <- nk + 1
    Array.sortInPlace keys
    let elo = Array.zeroCreate<int> nk
    let ehi = Array.zeroCreate<int> nk
    let ef1 = Array.zeroCreate<int> nk
    let ef2 = Array.zeroCreate<int> nk
    let ec = Array.init nk (fun _ -> Array.zeroCreate<float> 3)
    let ep = Array.init nk (fun _ -> Array.zeroCreate<float> 3)
    let mutable ne = 0
    let mutable i = 0
    while i < nk do
        elo.[ne] <- keys.[i] / 1000000
        ehi.[ne] <- keys.[i] / 1000 % 1000
        ef1.[ne] <- keys.[i] % 1000
        if i + 1 < nk && keys.[i + 1] / 1000 = keys.[i] / 1000 then
            ef2.[ne] <- keys.[i + 1] % 1000
            i <- i + 2
        else
            ef2.[ne] <- -1
            i <- i + 1
        let f2 = if ef2.[ne] < 0 then ef1.[ne] else ef2.[ne]
        for j in 0 .. 2 do
            let s = pts.[elo.[ne]].[j] + pts.[ehi.[ne]].[j]
            ec.[ne].[j] <- s / 2.0
            let t = fp.[ef1.[ne]].[j] + fp.[f2].[j]
            let cfp = t / 2.0
            let u = ec.[ne].[j] + cfp
            ep.[ne].[j] <- u / 2.0
        ne <- ne + 1

    // sums of the face points and of the edge centers around each point
    let tf = Array.init np (fun _ -> Array.zeroCreate<float> 3)
    let te = Array.init np (fun _ -> Array.zeroCreate<float> 3)
    let cf = Array.zeroCreate<int> np
    let ce = Array.zeroCreate<int> np
    for f in 0 .. nf - 1 do
        for k in 0 .. 3 do
            let v = faces.[f].[k]
            for j in 0 .. 2 do
                tf.[v].[j] <- tf.[v].[j] + fp.[f].[j]
            cf.[v] <- cf.[v] + 1
    for e in 0 .. ne - 1 do
        for v in [ elo.[e]; ehi.[e] ] do
            for j in 0 .. 2 do
                te.[v].[j] <- te.[v].[j] + ec.[e].[j]
            ce.[v] <- ce.[v] + 1

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    let newP = Array.init (np + nf + ne) (fun _ -> Array.zeroCreate<float> 3)
    for v in 0 .. np - 1 do
        let n = float cf.[v]
        let m1 = (n - 3.0) / n
        let m2 = 1.0 / n
        let m3 = 2.0 / n
        for j in 0 .. 2 do
            let afp = tf.[v].[j] / float cf.[v]
            let ame = te.[v].[j] / float ce.[v]
            let p1 = pts.[v].[j] * m1
            let p2 = afp * m2
            let p3 = ame * m3
            let p4 = p1 + p2
            newP.[v].[j] <- p4 + p3
    for f in 0 .. nf - 1 do
        newP.[np + f] <- fp.[f]
    for e in 0 .. ne - 1 do
        newP.[np + nf + e] <- ep.[e]

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    let newF = Array.init (4 * nf) (fun _ -> Array.zeroCreate<int> 4)
    for f in 0 .. nf - 1 do
        let q = Array.zeroCreate<int> 4
        let ed = Array.create 4 -1
        for k in 0 .. 3 do
            let a = faces.[f].[k]
            let b = faces.[f].[(k + 1) % 4]
            let lo = min a b
            let hi = max a b
            q.[k] <- a
            let mutable e = 0
            while ed.[k] < 0 && e < ne do
                if elo.[e] = lo && ehi.[e] = hi then ed.[k] <- np + nf + e
                e <- e + 1
        for k in 0 .. 3 do
            newF.[4 * f + k] <- [| q.[k]; ed.[k]; np + f; ed.[(k + 3) % 4] |]
    newP, newF

let mutable points =
    [| [| -1.0; 1.0; 1.0 |]; [| -1.0; -1.0; 1.0 |]; [| 1.0; -1.0; 1.0 |]; [| 1.0; 1.0; 1.0 |]
       [| 1.0; -1.0; -1.0 |]; [| 1.0; 1.0; -1.0 |]; [| -1.0; -1.0; -1.0 |]; [| -1.0; 1.0; -1.0 |] |]
let mutable faces =
    [| [| 0; 1; 2; 3 |]; [| 3; 2; 4; 5 |]; [| 5; 4; 6; 7 |]; [| 7; 0; 3; 5 |]; [| 7; 6; 1; 0 |]; [| 6; 1; 2; 4 |] |]
let sb = StringBuilder()
sb.Append("Catmull-Clark subdivision of a cube, 2 iterations\n") |> ignore
for it in 1 .. 2 do
    let (p, f) = subdivide points faces
    points <- p
    faces <- f
    sb.Append(sprintf "iteration %d: %d points, %d faces\n" it points.Length faces.Length) |> ignore
sb.Append("points\n") |> ignore
for i in 0 .. points.Length - 1 do
    sb.Append(sprintf "%d %s %s %s\n" i (fmt points.[i].[0]) (fmt points.[i].[1]) (fmt points.[i].[2])) |> ignore
sb.Append("faces\n") |> ignore
for i in 0 .. faces.Length - 1 do
    sb.Append(sprintf "%d %d %d %d %d\n" i faces.[i].[0] faces.[i].[1] faces.[i].[2] faces.[i].[3]) |> ignore
Console.Write(sb.ToString())
