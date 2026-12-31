// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let isqrt (n: int) =
    let mutable r = int (sqrt (float n))
    while r * r > n do r <- r - 1
    while (r + 1) * (r + 1) <= n do r <- r + 1
    r

// The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b = c*c, lowest first.
let triples (n: int) (coeff: int) =
    let found = ResizeArray<int * int * int>()
    for a in 1 .. n do
        for b in 1 .. a do
            let c2 = a * a + b * b + coeff * a * b
            let c = isqrt c2
            if c <= n && c * c = c2 then
                let t = [| a; b; c |] |> Array.sort
                found.Add((t.[0], t.[1], t.[2]))
    found |> Seq.sort |> Seq.toList

Console.OutputEncoding <- Text.UTF8Encoding(false)
printfn "Integer triangular triples for sides 1..13:"
for (angle, coeff) in [ (90, 0); (60, -1); (120, 1) ] do
    let t = triples 13 coeff
    printfn "  %3d degrees has %d solutions:" angle t.Length
    let parts = t |> List.map (fun (a, b, c) -> sprintf "(%d, %d, %d)" a b c)
    printfn "    [%s]" (String.Join(", ", parts))
let t60 = triples 10000 -1
printfn "Extra credit: %d" (t60 |> List.filter (fun (a, b, c) -> a <> b || b <> c) |> List.length)
