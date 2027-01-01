// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
open System
open System.Collections.Generic
open System.Diagnostics
open System.Globalization

let digitPowers (length: int) = Array.init 10 (fun d -> pown (int64 d) length)

// Tests every number; takes the digits off with division and looks their powers up in a table.
let byDivision (maxLen: int) =
    let found = List<int64>()
    for length in 1 .. maxLen do
        let power = digitPowers length
        let first = if length = 1 then 0L else pown 10L (length - 1)
        for n in first .. pown 10L length - 1L do
            let mutable rest = n
            let mutable total = 0L
            while rest > 0L do
                total <- total + power[int (rest % 10L)]
                rest <- rest / 10L
            if total = n then found.Add n
    found

// Tests every number; reads the digits from its text and computes each power again.
// pown is F#'s power for whole numbers; a hand-written loop would be faster here.
let byText (maxLen: int) =
    let found = List<int64>()
    for n in 0L .. pown 10L maxLen - 1L do
        let text = n.ToString CultureInfo.InvariantCulture
        let mutable total = 0L
        for c in text do
            total <- total + pown (int64 c - int64 '0') text.Length
        if total = n then found.Add n
    found

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one int64, 4 bits per digit. A table
// gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
type Combinations() =
    // The digit `d`, counted once.
    static let one (d: int) = 1L <<< (4 * d)
    let maxLength = 15 // the largest count that fits in 4 bits
    let countsOf = Array.init 1000 (fun i -> one (i / 100) + one (i / 10 % 10) + one (i % 10))
    let found = List<int64>()
    let mutable power = Array.empty<int64>
    let mutable low = 0L // the sums with the right number of digits: low <= total < high
    let mutable high = 0L

    let check (total: int64) (counts: int64) =
        if total >= low && total < high then
            let mutable seen = 0L
            let mutable rest = total
            for _ in 1 .. maxLength / 3 do
                seen <- seen + countsOf[int (rest % 1000L)]
                rest <- rest / 1000L
            if seen = counts then found.Add total

    // Fills `places` more places with the digits from `digit` down to 0.
    let rec extend (digit: int) (places: int) (total: int64) (counts: int64) =
        if digit = 0 then
            check total (counts + int64 places) // zeros add nothing to the sum
        else
            for times in 0 .. places do
                extend (digit - 1) (places - times) (total + int64 times * power[digit]) (counts + int64 times * one digit)

    member _.Search(maxLen: int) =
        for length in 1 .. maxLen do
            power <- digitPowers length
            high <- pown 10L length
            low <- if length = 1 then 0L else high / 10L
            extend 9 length 0L (int64 (maxLength - length)) // the check always reads 15 digits, so count the leading zeros too
        found.Sort()
        found

let report (name: string) (search: int -> List<int64>) (maxLen: int) =
    let watch = Stopwatch.StartNew()
    let found = search maxLen
    let ms = watch.Elapsed.TotalMilliseconds
    Console.WriteLine $"{name}, up to {maxLen} digits: {found.Count} found"
    Console.WriteLine(String.Join(" ", found))
    Console.Error.WriteLine(String.Format(CultureInfo.InvariantCulture, "{0}, up to {1} digits: {2:F3} ms", name, maxLen, ms))

report "Every number, by division" byDivision 6
report "Every number, by text" byText 6
report "Each combination of digits" (fun n -> Combinations().Search n) 6
report "Each combination of digits" (fun n -> Combinations().Search n) 15
