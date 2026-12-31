// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

Console.OutputEncoding <- Text.UTF8Encoding(false)

let dot (v1: float * float) (v2: float * float) = fst v1 * fst v2 + snd v1 * snd v2

let getAxes (poly: (float * float)[]) =
    [| for i in 0 .. poly.Length - 1 ->
        let (x1, y1) = poly.[i]
        let j = if i + 1 = poly.Length then 0 else i + 1
        let (x2, y2) = poly.[j]
        let (ex, ey) = (x1 - x2, y1 - y2)
        (-ey, ex) |]

let projectOntoAxis (poly: (float * float)[]) (axis: float * float) =
    let mutable minProj = dot axis poly.[0]
    let mutable maxProj = minProj
    for i in 1 .. poly.Length - 1 do
        let p = dot axis poly.[i]
        if p < minProj then minProj <- p
        elif p > maxProj then maxProj <- p
    (minProj, maxProj)

let projectionsOverlap (a: float * float) (b: float * float) =
    not (snd a < fst b || snd b < fst a)

let polygonsOverlap (poly1: (float * float)[]) (poly2: (float * float)[]) =
    Array.append (getAxes poly1) (getAxes poly2)
    |> Array.forall (fun axis ->
        projectionsOverlap (projectOntoAxis poly1 axis) (projectOntoAxis poly2 axis))

let polyStr (poly: (float * float)[]) =
    "{" + String.Join(", ", poly |> Array.map (fun (x, y) -> sprintf "{%d, %d}" (int64 x) (int64 y))) + "}"

let report n1 p1 n2 p2 =
    let r = if polygonsOverlap p1 p2 then "True" else "False"
    printfn "%s = %s, \n%s = %s \n=> %s and %s overlap? %s\n" n1 (polyStr p1) n2 (polyStr p2) n1 n2 r

let poly1 = [| (0.0, 0.0); (0.0, 2.0); (1.0, 4.0); (2.0, 2.0); (2.0, 0.0) |]
let poly2 = [| (4.0, 0.0); (4.0, 2.0); (5.0, 4.0); (6.0, 2.0); (6.0, 0.0) |]
let poly3 = [| (1.0, 0.0); (1.0, 2.0); (5.0, 4.0); (9.0, 2.0); (9.0, 0.0) |]

report "poly1" poly1 "poly2" poly2
report "poly1" poly1 "poly3" poly3
report "poly2" poly2 "poly3" poly3
