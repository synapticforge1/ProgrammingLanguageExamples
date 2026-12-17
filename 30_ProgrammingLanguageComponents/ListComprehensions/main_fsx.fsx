// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC list comprehension; Triples2 (List.collect) and Triples3 (filter a product) are added.
let pyth n = [ for a in [1..n] do
               for b in [a..n] do
               for c in [b..n] do
               if (a*a+b*b = c*c) then yield (a,b,c)]

let show (label: string) (ts: (int * int * int) list) =
    printfn "%s: [%s]" label (ts |> List.map (fun (a, b, c) -> sprintf "(%d, %d, %d)" a b c) |> String.concat ", ")

let n = 20
show "Triples1" (pyth n)

show "Triples2"
    ([1..n] |> List.collect (fun a ->
        [a..n] |> List.collect (fun b ->
            [b..n] |> List.collect (fun c ->
                if a*a + b*b = c*c then [(a, b, c)] else []))))

show "Triples3"
    ([ for a in 1..n do for b in 1..n do for c in 1..n -> (a, b, c) ]
     |> List.filter (fun (a, b, c) -> a*a + b*b = c*c && a <= b && b <= c))
