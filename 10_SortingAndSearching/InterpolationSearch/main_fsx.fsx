// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
// F# has no early return, so the loop is a tail-recursive function.

let interpolationSearch (a: int64[]) (value: int64) : int =
    let rec search low high =
        if low > high || value < a.[low] || value > a.[high] then
            -1
        elif a.[low] = a.[high] then
            low // value lies between two equal numbers, so it is that number
        else
            let index = low + int (float (high - low) / float (a.[high] - a.[low]) * float (value - a.[low]))
            if a.[index] = value then index
            elif a.[index] < value then search (index + 1) high
            else search low (index - 1)
    search 0 (a.Length - 1)

let show (a: int64[]) (value: int64) =
    let index = interpolationSearch a value
    if index >= 0 then printfn "%d: index %d" value index
    else printfn "%d: not in the list" value

let printList (a: int64[]) =
    printfn "[%s]" (a |> Array.map string |> String.concat ", ")

let numbers = [| 1L; 2L; 3L; 4L; 5L; 6L; 7L; 8L |]
printList numbers
for value in [ 6L; 1L; 8L; 0L; 9L ] do
    show numbers value

let primes = [| 2L; 3L; 5L; 7L; 11L; 13L; 17L; 19L; 23L; 29L; 31L |]
printList primes
for value in [ 2L; 3L; 13L; 29L; 31L; 1L; 12L; 40L ] do
    show primes value

let single = [| 4L |]
printList single
show single 4L
