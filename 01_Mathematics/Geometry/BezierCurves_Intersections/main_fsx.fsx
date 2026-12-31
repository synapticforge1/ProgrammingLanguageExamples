// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
open System
open System.Collections.Generic
open System.Globalization
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

type Spline = { C0: float; C1: float; C2: float }
type Curve = { X: Spline; Y: Spline }

let bernsteinToSpower (b0: float) (b1: float) (b2: float) : Spline =
    { C0 = b0; C1 = (2.0 * b1) - b0 - b2; C2 = b2 }

let splinePortion (s: Spline) (t0: float) (t1: float) : Spline =
    let t0t0 = t0 * t0
    let t0t1 = t0 * t1
    let t1t1 = t1 * t1
    let c2p1m0 = s.C2 + s.C1 - s.C0
    { C0 = s.C0 + (c2p1m0 * t0) - (s.C1 * t0t0)
      C1 = (s.C1 * t1t1) - (2.0 * s.C1 * t0t1) + (s.C1 * t0t0)
      C2 = s.C0 + (c2p1m0 * t1) - (s.C1 * t1t1) }

let curvePortion (c: Curve) t0 t1 : Curve =
    { X = splinePortion c.X t0 t1; Y = splinePortion c.Y t0 t1 }

let flatEnough (c: Curve) (tol: float) =
    let dx = c.X.C2 - c.X.C0
    let dy = c.Y.C2 - c.Y.C0
    let errorSquared = 0.125 * ((c.X.C1 * c.X.C1) + (c.Y.C1 * c.Y.C1))
    let lengthSquared = (dx * dx) + (dy * dy)
    errorSquared <= lengthSquared * tol * tol

// Some (x, y) when the segments intersect.
let testLineSegmentIntersection ax0 ax1 ay0 ay1 bx0 bx1 by0 by1 : (float * float) option =
    let anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
    let bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    let denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
    let ta = anumer / denom
    let tb = bnumer / denom
    if 0.0 <= ta && ta <= 1.0 && 0.0 <= tb && tb <= 1.0 then
        Some (((1.0 - ta) * ax0) + (ta * ax1), ((1.0 - ta) * ay0) + (ta * ay1))
    else None

let tooClose (x: float) (y: float) (pts: List<float * float>) (spacing: float) =
    pts |> Seq.exists (fun (px, py) -> abs (x - px) < spacing && abs (y - py) < spacing)

let rec recursion tp0 tp1 tq0 tq1 (P: Curve) (Q: Curve) (tol: float) (spacing: float) (maxPoints: int) (pts: List<float * float>) : unit =
    if pts.Count = maxPoints then ()
    elif not (flatEnough (curvePortion P tp0 tp1) tol) then
        let tpHalf = (0.5 * tp0) + (0.5 * tp1)
        if not (flatEnough (curvePortion Q tq0 tq1) tol) then
            let tqHalf = (0.5 * tq0) + (0.5 * tq1)
            recursion tp0 tpHalf tq0 tqHalf P Q tol spacing maxPoints pts
            recursion tp0 tpHalf tqHalf tq1 P Q tol spacing maxPoints pts
            recursion tpHalf tp1 tq0 tqHalf P Q tol spacing maxPoints pts
            recursion tpHalf tp1 tqHalf tq1 P Q tol spacing maxPoints pts
        else
            recursion tp0 tpHalf tq0 tq1 P Q tol spacing maxPoints pts
            recursion tpHalf tp1 tq0 tq1 P Q tol spacing maxPoints pts
    elif not (flatEnough (curvePortion Q tq0 tq1) tol) then
        let tqHalf = (0.5 * tq0) + (0.5 * tq1)
        recursion tp0 tp1 tq0 tqHalf P Q tol spacing maxPoints pts
        recursion tp0 tp1 tqHalf tq1 P Q tol spacing maxPoints pts
    else
        let p1 = curvePortion P tp0 tp1
        let q1 = curvePortion Q tq0 tq1
        match testLineSegmentIntersection p1.X.C0 p1.X.C2 p1.Y.C0 p1.Y.C2 q1.X.C0 q1.X.C2 q1.Y.C0 q1.Y.C2 with
        | Some (x, y) when not (tooClose x y pts spacing) -> pts.Add((x, y))
        | _ -> ()

let P = { X = bernsteinToSpower -1.0 0.0 1.0; Y = bernsteinToSpower 0.0 10.0 0.0 }
let Q = { X = bernsteinToSpower 2.0 -8.0 2.0; Y = bernsteinToSpower 1.0 2.0 3.0 }
let flatnessTolerance = 0.001
let pointSpacing = 0.000001 // max norm minimum spacing
let maxPoints = 10
let pts = List<float * float>()
recursion 0.0 1.0 0.0 1.0 P Q flatnessTolerance pointSpacing maxPoints pts
for (x, y) in pts do
    printfn "(%s, %s)" (x.ToString("F6", CultureInfo.InvariantCulture)) (y.ToString("F6", CultureInfo.InvariantCulture))
