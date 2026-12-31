// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// Note (.NET): round sends a half to the even neighbour: round 2.5 is 2.0, not 3.0.
open System
open System.Globalization

// Note (.NET): WriteLine follows the system's language and would print 0,1111111111 on a German system; the invariant
// culture always writes a point.
CultureInfo.CurrentCulture <- CultureInfo.InvariantCulture

let sciround (value: float) (sigfigs: int) =
    if value = 0.0 then
        0.0
    else
        let sign = if value < 0.0 then -1.0 else 1.0
        let absValue = abs value
        let exponent = int (floor (log10 absValue + 1.0))
        let pow10 n = 10.0 ** float n
        let sigfigp1 =
            int64 (truncate (absValue * pow10 (sigfigs - exponent + 1)))
            - int64 (truncate (absValue * pow10 (sigfigs - exponent))) * 10L
        let sigfig =
            int64 (truncate (absValue * pow10 (sigfigs - exponent)))
            - int64 (truncate (absValue * pow10 (sigfigs - exponent - 1))) * 10L
        let wholenumber =
            if sigfigp1 = 5L && sigfig % 2L = 0L then
                floor (absValue * pow10 (sigfigs - exponent))
            else
                round (absValue * pow10 (sigfigs - exponent))
        sign * wholenumber / pow10 (sigfigs - exponent)

let digt = 10

let numerators = [ yield! [ 1..18 ]; yield! [ 56998..57006 ] ]

for num in numerators do
    Console.WriteLine(sciround (float num / 9.0) digt)
    if num <= 18 then
        Console.WriteLine(sciround (float num / 7.0) digt)
