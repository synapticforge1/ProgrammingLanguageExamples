// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Printing is per argument so each line reads Fib(n) = value or None.
let fib = function
    | n when n < 0 -> None
    | n -> let rec fib2 = function
               | 0 -> 0
               | 1 -> 1
               | n -> fib2 (n-1) + fib2 (n-2)
            in Some (fib2 n)

for n in [-1; 0; 1; 2; 3; 4; 5; 10] do
    match fib n with
    | Some v -> printfn "Fib(%d) = %d" n v
    | None -> printfn "Fib(%d) = None" n
