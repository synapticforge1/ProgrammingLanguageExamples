// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// kdNode following field names in the paper.
type KdNode =
    { DomElt: float[]
      Split: int
      Left: KdNode option
      Right: KdNode option }

// k-dimensional rectangle: carried through the search as in the paper, though only the node counts matter here.
type HyperRect = { Min: float[]; Max: float[] }

let copyRect (hr: HyperRect) = { Min = Array.copy hr.Min; Max = Array.copy hr.Max }

/// Square of the euclidean distance.
let sqd (p: float[]) (q: float[]) =
    let mutable sum = 0.0
    for i in 0 .. p.Length - 1 do
        let d = p.[i] - q.[i]
        sum <- sum + d * d
    sum

/// Constructs the tree: sort on the split coordinate, take the median (largest index with the median value).
let rec nk2 (split: int) (exset: float[][]) : KdNode option =
    if exset.Length = 0 then
        None
    else
        let sorted = Array.sortBy (fun (p: float[]) -> p.[split]) exset
        let mutable m = sorted.Length / 2
        let d = sorted.[m]
        while m + 1 < sorted.Length && sorted.[m + 1].[split] = d.[split] do
            m <- m + 1
        let s2 = (split + 1) % d.Length
        Some
            { DomElt = sorted.[m]
              Split = split
              Left = nk2 s2 sorted.[0 .. m - 1]
              Right = nk2 s2 sorted.[m + 1 ..] }

/// Moore's table 6.4, with a count of the nodes visited: (nearest, squared distance, nodes visited).
let rec nn (kd: KdNode option) (target: float[]) (hr: HyperRect) (maxDistSqd: float) : float[] * float * int =
    match kd with
    | None -> ([||], Double.PositiveInfinity, 0)
    | Some node ->
        let s = node.Split
        let pivot = node.DomElt
        let leftHr = copyRect hr
        let rightHr = copyRect hr
        leftHr.Max.[s] <- pivot.[s]
        rightHr.Min.[s] <- pivot.[s]
        let nearerKd, nearerHr, furtherKd, furtherHr =
            if target.[s] <= pivot.[s] then node.Left, leftHr, node.Right, rightHr
            else node.Right, rightHr, node.Left, leftHr
        let n1, d1, v1 = nn nearerKd target nearerHr maxDistSqd
        let mutable nearest = n1
        let mutable distSqd = d1
        let mutable nodesVisited = 1 + v1
        let mutable maxD = if distSqd < maxDistSqd then distSqd else maxDistSqd
        let dPlane = (pivot.[s] - target.[s]) * (pivot.[s] - target.[s])
        if dPlane > maxD then
            (nearest, distSqd, nodesVisited)
        else
            let d = sqd pivot target
            if d < distSqd then
                nearest <- pivot
                distSqd <- d
                maxD <- distSqd
            let n2, d2, v2 = nn furtherKd target furtherHr maxD
            nodesVisited <- nodesVisited + v2
            if d2 < distSqd then
                nearest <- n2
                distSqd <- d2
            (nearest, distSqd, nodesVisited)

let fmt (p: float[]) =
    "[" + String.Join(", ", p |> Array.map (fun c -> c.ToString("F6", CultureInfo.InvariantCulture))) + "]"

let showNearest (heading: string) (root: KdNode option) (bounds: HyperRect) (p: float[]) =
    let nearest, distSqd, nodesVisited = nn root p bounds Double.PositiveInfinity
    printfn "%s:" heading
    printfn "Point:            %s" (fmt p)
    printfn "Nearest neighbor: %s" (fmt nearest)
    printfn "Distance:         %s" ((sqrt distSqd).ToString("F6", CultureInfo.InvariantCulture))
    printfn "Nodes visited:    %d" nodesVisited
    printfn ""

// minstd generator (start 1), so every language gets the same points
let mutable state = 1L

let randomValue () =
    state <- state * 48271L % 2147483647L
    float state / 2147483647.0

let randomPt (dim: int) : float[] = Array.init dim (fun _ -> randomValue ())

let randomPts (dim: int) (n: int) : float[][] = Array.init n (fun _ -> randomPt dim)

let wpBounds = { Min = [| 0.0; 0.0 |]; Max = [| 10.0; 10.0 |] }
let wp = [| [| 2.0; 3.0 |]; [| 5.0; 4.0 |]; [| 9.0; 6.0 |]; [| 4.0; 7.0 |]; [| 8.0; 1.0 |]; [| 7.0; 2.0 |] |]
showNearest "Wikipedia example data" (nk2 0 wp) wpBounds [| 9.0; 2.0 |]

let cubeBounds = { Min = [| 0.0; 0.0; 0.0 |]; Max = [| 1.0; 1.0; 1.0 |] }
let cloud = randomPts 3 1000
let query = randomPt 3
showNearest "k-d tree with 1000 random 3D points" (nk2 0 cloud) cubeBounds query
