// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the result is now the error text of main_py, the order of the checks follows main_py and the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let add (a:double, b:double) (x:double, y:double) = (a + x, b + y)
let sub (a:double, b:double) (x:double, y:double) = (a - x, b - y)
let magSqr (a:double, b:double) = a * a + b * b
let mag a:double = Math.Sqrt(magSqr a)
let mul (a:double, b:double) c = (a * c, b * c)
let div2 (a:double, b:double) c = (a / c, b / c)
let perp (a:double, b:double) = (-b, a)
let norm a = div2 a (mag a)

let circlePoints p q (radius:double) =
    let diameter = radius * 2.0
    let pq = sub p q
    let magPQ = mag pq
    let midpoint = div2 (add p q) 2.0
    let halfPQ = magPQ / 2.0
    let magMidC = Math.Sqrt(Math.Abs(radius * radius - halfPQ * halfPQ))
    let midC = mul (norm (perp pq)) magMidC
    let center1 = add midpoint midC
    let center2 = sub midpoint midC
    if radius = 0.0 then Error "radius of zero"
    else if p = q then Error "coincident points gives infinite number of Circles"
    else if diameter < magPQ then Error "separation of points > diameter"
    else Ok (center2, center1)

let show (p: float * float) (q: float * float) (r: float) =
    printf "Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %s\nYou can construct the following circles:\n"
        (fmt (fst p)) (fmt (snd p)) (fmt (fst q)) (fmt (snd q)) (r.ToString("F6", CultureInfo.InvariantCulture))
    match circlePoints p q r with
    | Ok ((x1, y1), (x2, y2)) ->
        printf "  Circle(x=%s, y=%s, r=%s)\n  Circle(x=%s, y=%s, r=%s)\n\n" (fmt x1) (fmt y1) (fmt (abs r)) (fmt x2) (fmt y2) (fmt (abs r))
    | Error msg -> printf "  ERROR: %s\n\n" msg

show (0.1234, 0.9876) (0.8765, 0.2345) 2.0
show (0.0, 2.0) (0.0, 0.0) 1.0
show (0.1234, 0.9876) (0.1234, 0.9876) 2.0
show (0.1234, 0.9876) (0.8765, 0.2345) 0.5
show (0.1234, 0.9876) (0.1234, 0.9876) 0.0
