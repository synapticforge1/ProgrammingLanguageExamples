// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output (index results). See ATTRIBUTION.md.
let rec binarySearch (myArray: int[], low: int, high: int, value: int) : int =
    if high < low then
        -1
    else
        let mid = (low + high) / 2

        if myArray.[mid] > value then
            binarySearch (myArray, low, mid - 1, value)
        else if myArray.[mid] < value then
            binarySearch (myArray, mid + 1, high, value)
        else
            mid

let binarySearchIt (myArray: int[], value: int) : int =
    let mutable low = 0
    let mutable high = myArray.Length - 1
    let mutable result = -1
    while result < 0 && low <= high do
        let mid = low + (high - low) / 2
        if myArray.[mid] = value then result <- mid
        elif myArray.[mid] < value then low <- mid + 1
        else high <- mid - 1
    result

let report (x: int) (i: int) =
    if i >= 0 then printfn "%d is at index %d." x i
    else printfn "%d is not found." x

let a = [| -31; 0; 1; 2; 2; 4; 65; 83; 99; 782 |]
report 2 (binarySearchIt (a, 2))
report 782 (binarySearchIt (a, 782))
report 5 (binarySearch (a, 0, a.Length - 1, 5))
report -31 (binarySearch (a, 0, a.Length - 1, -31))
