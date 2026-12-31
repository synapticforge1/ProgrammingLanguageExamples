// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

type Point = { X: int; Y: int }

// true if the three points make a counter-clockwise turn
let ccw (a: Point) (b: Point) (c: Point) =
    ((b.X - a.X) * (c.Y - a.Y)) > ((b.Y - a.Y) * (c.X - a.X))

let convexHull (pts: Point list) : Point list =
    if List.isEmpty pts then []
    else
        // List.sortBy is stable: ties in x keep input order, as main_py.py's list.sort does
        let p = pts |> List.sortBy (fun q -> q.X) |> Array.ofList
        let h = Collections.Generic.List<Point>()

        // lower hull
        for pt in p do
            while h.Count >= 2 && not (ccw h.[h.Count - 2] h.[h.Count - 1] pt) do
                h.RemoveAt(h.Count - 1)
            h.Add pt

        // upper hull
        let t = h.Count + 1
        for i in p.Length - 2 .. -1 .. 0 do
            let pt = p.[i]
            while h.Count >= t && not (ccw h.[h.Count - 2] h.[h.Count - 1] pt) do
                h.RemoveAt(h.Count - 1)
            h.Add pt

        h.RemoveAt(h.Count - 1)
        List.ofSeq h

let points =
    [ (16, 3); (12, 17); (0, 6); (-4, -6); (16, 6)
      (16, -7); (16, -3); (17, -4); (5, 19); (19, -8)
      (3, 16); (12, 13); (3, -4); (17, 5); (-3, 15)
      (-3, -9); (0, 11); (-9, -3); (-4, -2); (12, 10) ]
    |> List.map (fun (x, y) -> { X = x; Y = y })

let hull = convexHull points
let text = hull |> List.map (fun q -> sprintf "(%d, %d)" q.X q.Y) |> String.concat ", "
printfn "Convex Hull: [%s]" text
