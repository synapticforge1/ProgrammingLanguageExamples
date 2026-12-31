// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).

/// Returns a curried function to calculate the nth root.
let nthRoot (precision: int) (n: float) (x: float) =
    let threshold = 1.0 / 10.0 ** float precision
    let rec loop a =
        // Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        let b = (1.0 / n) * ((n - 1.0) * a + x / a ** (n - 1.0))
        if abs (a - b) < threshold then b else loop b
    loop (x / n)

let rootName n =
    match n with
    | 1 -> "identity"
    | 2 -> "square root"
    | 3 -> "cube root"
    | _ -> $"{n}th root"

let printNthRootTable (header: string) inputs =
    printfn "%s" header
    printfn "%s" (String.replicate 50 "-")
    for (precision, n, x) in inputs do
        let desc = $"{rootName n} of {x} at precision {precision}"
        printfn "%-40s -> %.*f" desc precision (nthRoot precision (float n) (float x))

printNthRootTable "Nth Root:" [ (10, 5, 34); (20, 10, 42); (30, 2, 5) ]
