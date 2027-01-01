// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
// F# has no early return, so the loops are tail-recursive functions.

let jumpSearch (a: int64[]) (value: int64) : int =
    let length = a.Length
    let jump = int (sqrt (float length))
    // jump ahead while the block from left to right ends below value; gives the last left and right
    let rec findBlock left right =
        if left < length && a.[left] <= value then
            let right = min (length - 1) (left + jump)
            if a.[left] <= value && a.[right] >= value then (left, right)
            else findBlock (left + jump) right
        else
            (left, right)
    let (left, right) = findBlock 0 0
    if left >= length || a.[left] > value then
        -1
    else
        let right = min (length - 1) right
        let rec scan i =
            if i > right || a.[i] > value then -1
            elif a.[i] = value then i
            else scan (i + 1)
        scan left

let show (a: int64[]) (value: int64) =
    let index = jumpSearch a value
    if index >= 0 then printfn "%d: index %d" value index
    else printfn "%d: not in the list" value

let printList (a: int64[]) =
    printfn "[%s]" (a |> Array.map string |> String.concat ", ")

let numbers = [| 1L; 2L; 3L; 4L; 5L; 6L; 7L; 8L; 9L |]
printList numbers
for value in [ 5L; 1L; 9L; 0L; 10L ] do
    show numbers value

let primes = [| 2L; 3L; 5L; 7L; 11L; 13L; 17L; 19L; 23L; 29L; 31L |]
printList primes
for value in [ 2L; 3L; 13L; 29L; 31L; 1L; 12L; 40L ] do
    show primes value
