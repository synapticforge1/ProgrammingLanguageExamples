// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let generateFibonacci n =
    Seq.unfold (fun (a: bigint, b: bigint) -> Some(a, (b, a + b))) (1I, 1I)
    |> Seq.take n
    |> Seq.toList

let numbers = generateFibonacci 1000

let firstDigits = Array.create 10 0
for number in numbers do
    let digit = int ((string number).[0]) - int '0'
    firstDigits.[digit] <- firstDigits.[digit] + 1

printfn "%-12s%-12s%-12s" "digit" "actual" "expected"
for i in 1 .. 9 do
    let actual = float firstDigits.[i] / float (List.length numbers)
    let expected = log10 (1.0 + 1.0 / float i)
    printfn "%-12d%-12.6f%-12.6f" i actual expected
