// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.IO
open System.Text

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let subject = [ (50.0, 150.0); (200.0, 50.0); (350.0, 150.0); (350.0, 300.0); (250.0, 300.0); (200.0, 250.0); (150.0, 350.0); (100.0, 250.0); (100.0, 200.0) ]
let clipper = [ (100.0, 100.0); (300.0, 100.0); (300.0, 300.0); (100.0, 300.0) ]

let isInside (ax, ay) (bx, by) (cx, cy) = (bx - ax) * (cy - ay) > (by - ay) * (cx - ax)

let getIntersection (ax, ay) (bx, by) (px, py) (qx, qy) =
    let a1, b1 = by - ay, ax - bx
    let c1 = a1 * ax + b1 * ay
    let a2, b2 = qy - py, px - qx
    let c2 = a2 * px + b2 * py
    let d = a1 * b2 - a2 * b1
    ((b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d)

let clipPolygon (subject: (float * float) list) (clipper: (float * float) list) =
    let clipArr = Array.ofList clipper
    let mutable result = Array.ofList subject
    for i in 0 .. clipArr.Length - 1 do
        let input = result
        let output = ResizeArray<float * float>()
        let a = clipArr.[(i + clipArr.Length - 1) % clipArr.Length]
        let b = clipArr.[i]
        for j in 0 .. input.Length - 1 do
            let p = input.[(j + input.Length - 1) % input.Length]
            let q = input.[j]
            if isInside a b q then
                if not (isInside a b p) then output.Add(getIntersection a b p q)
                output.Add q
            elif isInside a b p then
                output.Add(getIntersection a b p q)
        result <- output.ToArray()
    List.ofArray result

// hundredths as an integer, so every language writes the same text: 116.67
let svgPath (pts: (float * float) list) =
    let parts =
        pts |> List.mapi (fun i (x, y) ->
            let xi = int64 (Math.Floor(x * 100.0 + 0.5))
            let yi = int64 (Math.Floor(y * 100.0 + 0.5))
            sprintf "%s %d.%02d %d.%02d" (if i = 0 then "M" else "L") (xi / 100L) (xi % 100L) (yi / 100L) (yi % 100L))
    String.Join(" ", parts) + " Z"

let result = clipPolygon subject clipper

printfn "Clipped polygon:"
for (x, y) in result do
    printfn "(%s, %s)" (fmt x) (fmt y)

let svg =
    "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n" +
    "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n" +
    "<path d=\"" + svgPath subject + "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n" +
    "<path d=\"" + svgPath clipper + "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n" +
    "<path d=\"" + svgPath result + "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n" +
    "</svg>\n"
File.WriteAllBytes("plot.svg", UTF8Encoding(false).GetBytes svg)
printfn "Wrote plot.svg"
