// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One Task per number on the thread pool; Task.WhenAll keeps the input order.
open System
open System.Threading.Tasks

let lowestFactor (n: uint64) (start: uint64) : uint64 =
    if n % 2UL = 0UL then 2UL
    else
        let searchMax = uint64 (sqrt (float n)) + 1UL
        let mutable i = start
        let mutable found = n
        while i < searchMax && found = n do
            if n % i = 0UL then found <- i
            i <- i + 2UL
        found

let numbers =
    [| 112272537195293UL; 112582718962171UL; 112272537095293UL
       115280098190773UL; 115797840077099UL; 1099726829285419UL |]

let tasks = numbers |> Array.map (fun n -> Task.Run(fun () -> lowestFactor n 3UL))
let lowest = Task.WhenAll(tasks).GetAwaiter().GetResult()

printfn "For these numbers:"
for n in numbers do printfn "%d" n

let mutable best = 0
for i in 1 .. numbers.Length - 1 do
    if lowest.[i] > lowest.[best] || (lowest.[i] = lowest.[best] && numbers.[i] > numbers.[best]) then
        best <- i

let factors = ResizeArray<uint64>()
let mutable num = numbers.[best]
let mutable low = lowest.[best]
while num > 1UL do
    factors.Add low
    num <- num / low
    low <- lowestFactor num (max low 3UL)

printfn "The one with the largest minimum prime factor is %d:" numbers.[best]
printfn "All its prime factors in order are: [%s]" (String.Join(", ", factors))
