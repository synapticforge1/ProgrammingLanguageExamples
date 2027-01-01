// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
let fibonacciSearch (lys: int64[]) (value: int64) : int =
    let mutable fibMMinus2 = 0
    let mutable fibMMinus1 = 1
    let mutable fibM = fibMMinus1 + fibMMinus2
    while fibM < lys.Length do
        fibMMinus2 <- fibMMinus1
        fibMMinus1 <- fibM
        fibM <- fibMMinus1 + fibMMinus2
    let mutable index = -1
    let mutable found = -1
    while found = -1 && fibM > 1 do
        let i = min (index + fibMMinus2) (lys.Length - 1)
        if lys.[i] < value then
            fibM <- fibMMinus1
            fibMMinus1 <- fibMMinus2
            fibMMinus2 <- fibM - fibMMinus1
            index <- i
        elif lys.[i] > value then
            fibM <- fibMMinus2
            fibMMinus1 <- fibMMinus1 - fibMMinus2
            fibMMinus2 <- fibM - fibMMinus1
        else
            found <- i
    if found <> -1 then found
    elif fibMMinus1 <> 0 && index < lys.Length - 1 && lys.[index + 1] = value then index + 1
    else -1

let show (lys: int64[]) (value: int64) =
    let index = fibonacciSearch lys value
    if index >= 0 then printfn "%d: index %d" value index
    else printfn "%d: not in the list" value

let printList (lys: int64[]) =
    printfn "[%s]" (lys |> Array.map string |> String.concat ", ")

let numbers = [| 1L; 2L; 3L; 4L; 5L; 6L; 7L; 8L; 9L; 10L; 11L |]
printList numbers
for value in [ 6L; 1L; 11L; 0L; 12L ] do
    show numbers value

let primes = [| 2L; 3L; 5L; 7L; 11L; 13L; 17L; 19L; 23L; 29L; 31L |]
printList primes
for value in [ 2L; 3L; 13L; 29L; 31L; 1L; 12L; 40L ] do
    show primes value
