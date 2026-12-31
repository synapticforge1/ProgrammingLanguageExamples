// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let fib = Seq.unfold (fun (a, b) -> Some(a, (b, a + b))) (1, 2)

let sequenceDownFromN n =
    let below = fib |> Seq.takeWhile (fun s -> s < n) |> Seq.toList
    List.rev (below @ [ Seq.item below.Length fib ])

let zeckendorf n =
    if n = 0 then
        [ 0 ]
    else
        let seq = sequenceDownFromN n
        let digits, nleft =
            seq |> List.mapFold (fun nleft s -> if s <= nleft then 1, nleft - s else 0, nleft) n
        if nleft <> 0 then failwith "Check all of n is accounted for"
        if List.sum (List.map2 (*) digits seq) <> n then failwith "Assert digits are correct"
        // Remove any zeroes padding L.H.S.
        digits |> List.skipWhile (fun d -> d = 0)

let n = 20
printfn "Fibonacci digit multipliers: [%s]" (sequenceDownFromN n |> List.map string |> String.concat ", ")
for i in 0 .. n do
    printfn "%3i: %8s" i (zeckendorf i |> List.map string |> String.concat "")
