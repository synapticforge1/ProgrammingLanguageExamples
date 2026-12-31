// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// An uncertain number: a value with a one-sigma error (Delta). A plain float is the other operand kind.
[<CustomEquality; NoComparison>]
type I =
    { Value: float; Delta: float }
    override this.Equals(o) = match o with :? I as p -> this.Value = p.Value && this.Delta = p.Delta | _ -> false
    override this.GetHashCode() = hash (this.Value, this.Delta)
    static member Make(v: float, d: float) = { Value = v; Delta = abs d }
    member this.Reciprocal() = I.Make(1.0 / this.Value, this.Delta / (this.Value * this.Value))
    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form ("R"), ".0" on a whole number (D74: the last digits of the full values depend on the math library)
    static member Fmt(x: float) =
        let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
        if s.Contains "." || s.Contains "E" then s else s + ".0"
    override this.ToString() =
        "I(value=" + I.Fmt(this.Value) + ", delta=" + I.Fmt(this.Delta) + ")"
    static member (~-) (a: I) = I.Make(-a.Value, a.Delta)
    static member (+) (a: I, b: I) = I.Make(a.Value + b.Value, sqrt (a.Delta * a.Delta + b.Delta * b.Delta))
    static member (+) (a: I, c: float) = I.Make(a.Value + c, a.Delta)
    static member (-) (a: I, b: I) = a + (-b)
    static member (-) (a: I, c: float) = a + (-c)
    static member (*) (a: I, b: I) =
        let f = a.Value * b.Value
        let p = a.Delta / a.Value
        let q = b.Delta / b.Value
        I.Make(f, f * sqrt (p * p + q * q))
    static member (*) (a: I, c: float) = I.Make(a.Value * c, a.Delta * c)
    static member (/) (a: I, b: I) = a * b.Reciprocal()
    static member (/) (a: I, c: float) = I.Make(a.Value / c, a.Delta / c)
    member this.Pow(c: float) =
        let f = Math.Pow(this.Value, c)
        I.Make(f, f * c * (this.Delta / this.Value))

let distance (x1: I, y1: I) (x2: I, y2: I) =
    let dx = x1 - x2
    let dy = y1 - y2
    (dx.Pow 2.0 + dy.Pow 2.0).Pow 0.5

let x1 = I.Make(100.0, 1.1)
let x2 = I.Make(200.0, 2.2)
let y1 = I.Make(50.0, 1.2)
let y2 = I.Make(100.0, 2.3)

printfn "Distance between points"
printfn "  p1: (%O, %O)" x1 y1
printfn "  and p2: (%O, %O)" x2 y2
printfn "  = %O" (distance (x1, y1) (x2, y2))
