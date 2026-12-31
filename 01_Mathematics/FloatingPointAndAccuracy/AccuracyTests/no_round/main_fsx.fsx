// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
open System
open System.Globalization

// Note (.NET): WriteLine follows the system's language and would print 0,1111111111111111 on a German system; the
// invariant culture always writes a point.
CultureInfo.CurrentCulture <- CultureInfo.InvariantCulture

// Note (F#): the printfn formats show fewer digits of 1.0 / 9.0: %A gives 0.1111111111, %f and %g give 0.111111.
let show first last =
    for n in first .. last do
        Console.WriteLine(float n / 9.0)

show 1 18
show 56998 57006
