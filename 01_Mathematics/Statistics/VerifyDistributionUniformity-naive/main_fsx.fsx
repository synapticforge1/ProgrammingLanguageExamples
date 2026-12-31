// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
open System.Collections.Generic

let M = 2147483647L
let mutable state = 1L

let dice5 () =
    state <- state * 48271L % M
    1 + int (state * 5L / M)

let checkDist (gen: unit -> int) nRepeats (tolerance: float) =
    let occurs = SortedDictionary<int, int>()
    for _ in 1 .. nRepeats do
        let d = gen ()
        occurs.[d] <- (match occurs.TryGetValue d with
                       | true, c -> c + 1
                       | _ -> 1)

    let expected = nRepeats / occurs.Count
    let maxError = int (float expected * tolerance / 100.0)
    printfn "Repetitions = %d, Expected = %d" nRepeats expected
    printfn "Tolerance = %g%%, Max Error = %d\n" tolerance maxError
    printfn "Integer   Occurrences   Error  Acceptable"
    let mutable allAcceptable = true
    for KeyValue(k, v) in occurs do
        let error = abs (v - expected)
        let acceptable = if error <= maxError then "Yes" else "No"
        if acceptable = "No" then allAcceptable <- false
        printfn "  %d        %5d      %5d     %s" k v error acceptable

    printfn "\nAcceptable overall: %s" (if allAcceptable then "Yes" else "No")

checkDist dice5 1000000 0.5
printfn ""
checkDist dice5 100000 0.5
