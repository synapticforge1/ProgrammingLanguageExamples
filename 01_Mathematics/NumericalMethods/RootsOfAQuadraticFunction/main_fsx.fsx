// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// each number rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form, written like Python's repr
let num (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture).Replace('E', 'e')
    if s.Contains "." || s.Contains "e" then s else s + ".0"

type Complex =
    { R: float; I: float }
    override this.ToString() =
        if this.I = 0.0 then num this.R
        elif this.R = 0.0 then $"{num this.I}i"
        else $"{num this.R} + {num this.I}i"

type Solution =
    | Real of float * float
    | NonReal of Complex * Complex
    override this.ToString() =
        match this with
        | Real(x1, x2) when x1 = x2 -> $"X1,2 = {num x1}"
        | Real(x1, x2) -> $"X1 = {num x1}, X2 = {num x2}"
        | NonReal(x1, x2) -> $"X1 = {x1}, X2 = {x2}"

type Equation(a: float, b: float, c: float) =
    override _.ToString() = $"Equation({num a}, {num b}, {num c})"

    member _.QuadraticRoots =
        let a2 = a + a
        let d = b * b - 4.0 * a * c // discriminant
        if d < 0.0 then
            let r = -b / a2
            let i = sqrt -d / a2
            NonReal({ R = r; I = i }, { R = r; I = -i })
        else
            // avoid calculating -b +/- sqrt(d), to avoid any
            // subtractive cancellation when it is near zero.
            let r = if b < 0.0 then (-b + sqrt d) / a2 else (-b - sqrt d) / a2
            Real(r, c / (a * r))

let equations =
    [ Equation(1.0, 22.0, -1323.0)   // two distinct real roots
      Equation(6.0, -23.0, 20.0)     // with a != 1.0
      Equation(1.0, -1.0e9, 1.0)     // with one root near zero
      Equation(1.0, 2.0, 1.0)        // one real root (double root)
      Equation(1.0, 0.0, 1.0)        // two imaginary roots
      Equation(1.0, 1.0, 1.0) ]      // two complex roots

for eq in equations do
    printfn "%s\n%s" (eq.ToString()) (eq.QuadraticRoots.ToString())
