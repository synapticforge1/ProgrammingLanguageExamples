// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
let binarySearch (lys: int64[]) (value: int64) : int =
    let mutable first = 0
    let mutable last = lys.Length - 1
    let mutable index = -1
    while first <= last && index = -1 do
        let mid = (first + last) / 2
        if lys.[mid] = value then index <- mid
        elif value < lys.[mid] then last <- mid - 1
        else first <- mid + 1
    index

let exponentialSearch (lys: int64[]) (value: int64) : int =
    if lys.[0] = value then
        0
    else
        let mutable index = 1
        while index < lys.Length && lys.[index] <= value do
            index <- index * 2
        binarySearch lys.[.. (min index lys.Length) - 1] value

let show (lys: int64[]) (value: int64) =
    let index = exponentialSearch lys value
    if index >= 0 then printfn "%d: index %d" value index
    else printfn "%d: not in the list" value

let printList (lys: int64[]) =
    printfn "[%s]" (lys |> Array.map string |> String.concat ", ")

let numbers = [| 1L; 2L; 3L; 4L; 5L; 6L; 7L; 8L |]
printList numbers
for value in [ 3L; 1L; 8L; 0L; 9L ] do
    show numbers value

let primes = [| 2L; 3L; 5L; 7L; 11L; 13L; 17L; 19L; 23L; 29L; 31L |]
printList primes
for value in [ 2L; 3L; 13L; 29L; 31L; 1L; 12L; 40L ] do
    show primes value
