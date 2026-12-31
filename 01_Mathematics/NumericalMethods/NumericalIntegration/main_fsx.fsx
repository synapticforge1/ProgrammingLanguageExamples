// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
// integration methods
let left f dx x = f x * dx
let right f dx x = f (x + dx) * dx
let mid f dx x = f (x + dx / 2.0) * dx
let trapez f dx x = (f x + f (x + dx)) * dx / 2.0
let simpson f dx x = (f x + 4.0 * f (x + dx / 2.0) + f (x + dx)) * dx / 6.0

// common integration function
let integrate a b f n method =
    let dx = (b - a) / float n
    [0..n-1] |> Seq.map (fun i -> a + float i * dx) |> Seq.sumBy (method f dx)

// test cases
let methods = [ "leftRect", left; "midRect", mid; "rightRect", right; "trapezium", trapez; "simpson", simpson ]
let cases = [
    "cube",       (fun x -> x * x * x), 0.0, 1.0,    100
    "reciprocal", (fun x -> 1.0 / x),   1.0, 100.0,  1000
    "identity",   (fun x -> x),         0.0, 5000.0, 5000000
    "identity",   (fun x -> x),         0.0, 6000.0, 6000000
]

// execute and output
Seq.allPairs (Seq.allPairs cases [ "steps"; "steps and fractions" ]) methods
|> Seq.map (fun (((name, f, a, b, n), note), (rule, method)) -> name, rule, a, b, n, note, integrate a b f n method)
|> Seq.iter (fun (name, rule, a, b, n, note, result) ->
    printf "%s integrated using %s\n  from %.1f to %.1f (%d %s) = %.7f\n" name rule a b n note result)
