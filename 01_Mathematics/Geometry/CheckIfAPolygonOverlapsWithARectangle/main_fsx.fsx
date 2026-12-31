// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

type Vector2 = { X: float; Y: float }
type Projection = { Min: float; Max: float }
type Rectangle = { X: float; Y: float; W: float; H: float }

let dot (v1: Vector2) (v2: Vector2) = v1.X * v2.X + v1.Y * v2.Y

// a polygon is an array of (x, y) vertices
let getAxes (poly: (float * float)[]) =
    poly
    |> Array.mapi (fun i (x1, y1) ->
        let j = if i + 1 = poly.Length then 0 else i + 1
        let (x2, y2) = poly[j]
        let edge = { X = x1 - x2; Y = y1 - y2 }
        { X = -edge.Y; Y = edge.X })

let projectOntoAxis (poly: (float * float)[]) (axis: Vector2) =
    let (x0, y0) = poly[0]
    let mutable minVal = dot axis { X = x0; Y = y0 }
    let mutable maxVal = minVal
    for i in 1 .. poly.Length - 1 do
        let (x, y) = poly[i]
        let p = dot axis { X = x; Y = y }
        if p < minVal then minVal <- p
        elif p > maxVal then maxVal <- p
    { Min = minVal; Max = maxVal }

let projectionsOverlap (p1: Projection) (p2: Projection) =
    not (p1.Max < p2.Min || p2.Max < p1.Min)

let rectToPolygon (r: Rectangle) =
    [| (r.X, r.Y); (r.X, r.Y + r.H); (r.X + r.W, r.Y + r.H); (r.X + r.W, r.Y) |]

let polygonOverlapsRect (poly1: (float * float)[]) (rect: Rectangle) =
    let poly2 = rectToPolygon rect
    Array.append (getAxes poly1) (getAxes poly2)
    |> Array.forall (fun axis -> projectionsOverlap (projectOntoAxis poly1 axis) (projectOntoAxis poly2 axis))

// all coordinates here are whole numbers, printed as integers
let polyString (poly: (float * float)[]) =
    let parts = poly |> Array.map (fun (x, y) -> sprintf "{%d, %d}" (int x) (int y))
    "{ " + String.Join(", ", parts) + " }"

let pyBool (b: bool) = if b then "True" else "False"

let poly = [| (0.0, 0.0); (0.0, 2.0); (1.0, 4.0); (2.0, 2.0); (2.0, 0.0) |]
let rect1 = { X = 4.0; Y = 0.0; W = 2.0; H = 2.0 }
let rect2 = { X = 1.0; Y = 0.0; W = 8.0; H = 2.0 }

printfn "poly = %s,   rect1 = %s   =>   poly and rect1 overlap? %s" (polyString poly) (polyString (rectToPolygon rect1)) (pyBool (polygonOverlapsRect poly rect1))
printfn "poly = %s,   rect2 = %s   =>   poly and rect2 overlap? %s" (polyString poly) (polyString (rectToPolygon rect2)) (pyBool (polygonOverlapsRect poly rect2))
