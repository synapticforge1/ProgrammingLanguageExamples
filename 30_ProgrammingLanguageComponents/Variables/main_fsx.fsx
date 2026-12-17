// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let show (example1: obj) (example2: float) (example3: bool) (example4: string) =
    printfn "%O %s %s %s" example1 (example2.ToString("F1", System.Globalization.CultureInfo.InvariantCulture)) (if example3 then "True" else "False") example4

let mutable example1 = box 3           // RC: let mutable y = "mutable"  // Mutable string
let example2 = 3.0                     // RC: let x = 5  // Int
let example3 = true
let example4 = "hello"
show example1 example2 example3 example4

example1 <- box "goodbye"              // RC: sum <- sum + 1  (assignment to a mutable)
show example1 example2 example3 example4
