// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
open System
open System.Globalization

// shortest round-trip form, plus ".0" on a whole number, like Python's repr
let fmt (v : double) =
    let v = if v = 0.0 then 0.0 else v
    let s = v.ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

type Vector(x : double, y : double, z : double) =
    member this.x = x
    member this.y = y
    member this.z = z
    static member (-) (lhs : Vector, rhs : Vector) =
        Vector(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z)
    static member (*) (lhs : Vector, rhs : double) =
        Vector(lhs.x * rhs, lhs.y * rhs, lhs.z * rhs)
    override this.ToString() =
        String.Format("[{0}, {1}, {2}]", fmt x, fmt y, fmt z)

let Dot (lhs:Vector) (rhs:Vector) =
    lhs.x * rhs.x + lhs.y * rhs.y + lhs.z * rhs.z

let IntersectPoint rayVector rayPoint planeNormal planePoint =
    let diff = rayPoint - planePoint
    let prod1 = Dot diff planeNormal
    let prod2 = Dot rayVector planeNormal
    let prod3 = prod1 / prod2
    rayPoint - rayVector * prod3

let rv = Vector(0.0, -1.0, -1.0)
let rp = Vector(0.0, 0.0, 10.0)
let pn = Vector(0.0, 0.0, 1.0)
let pp = Vector(0.0, 0.0, 5.0)
let ip = IntersectPoint rv rp pn pp
Console.WriteLine("intersection at {0}", ip)
