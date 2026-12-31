// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// a whole number gets ".0", like Python's repr (the result here is exactly 5.0)
let fmt (x: float) =
    let s = x.ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let lineIntersect ax1 ay1 ax2 ay2 bx1 by1 bx2 by2 =
    let d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1)
    if d = 0.0 then None
    else
        let uA = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d
        let uB = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d
        if not (0.0 <= uA && uA <= 1.0 && 0.0 <= uB && uB <= 1.0) then None
        else Some (ax1 + uA * (ax2 - ax1), ay1 + uA * (ay2 - ay1))

match lineIntersect 4.0 0.0 6.0 10.0 0.0 3.0 10.0 7.0 with
| Some (x, y) -> printfn "(%s, %s)" (fmt x) (fmt y)
| None -> printfn "None"
