// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
type Fitting() =
    static let parts = 4
    static let partDigits = 15
    static let maxDigits = parts * partDigits
    static let partLimit = 1_000_000_000_000_000L
    static let unit = Array.init partDigits (fun i -> pown 10L (partDigits - 1 - i)) // what one of each digit in a part is worth
    let rows count columns = Array.init count (fun _ -> Array.zeroCreate columns)
    let power: int64[][] = rows 10 parts
    // One row for each digit, made once, so that the search creates no objects.
    let totals: int64[][] = rows 10 parts
    let tops: int64[][] = rows 10 parts
    let seenBefore: int[][] = rows 11 10
    let count = Array.zeroCreate<int> 10
    let found = List<string>() // with zeros in front, so that sorting texts sorts numbers
    let mutable length = 0

    // Sets result to sum + times * power.
    let add (sum: int64[]) (power: int64[]) (times: int) (result: int64[]) =
        let mutable carry = 0L
        for i in parts - 1 .. -1 .. 0 do
            let value = sum[i] + power[i] * int64 times + carry
            carry <- value / partLimit
            result[i] <- value - carry * partLimit

    let digitAt (sum: int64[]) (place: int) = int (sum[place / partDigits] / unit[place % partDigits] % 10L)

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    // The sum so far is in totals[digit].
    let rec fill (digit: int) (places: int) (alreadyFixed: int) (alreadySmall: int) =
        let total = totals[digit]
        let top = tops[digit]
        add total power[digit] places top
        let seen = seenBefore[digit]
        seenBefore[digit + 1].CopyTo(seen, 0)
        let first = maxDigits - length // the place of the first digit; those before it must stay 0
        let mutable place = alreadyFixed
        let mutable small = alreadySmall
        let mutable fits = true
        let mutable same = true
        while fits && same && place < maxDigits do
            let d = digitAt total place
            if d <> digitAt top place then
                same <- false
            else
                if place < first then
                    fits <- d = 0
                elif d = 0 && place = first && length > 1 then
                    fits <- false
                else
                    seen[d] <- seen[d] + 1
                    if d > digit then
                        fits <- seen[d] <= count[d]
                    else
                        small <- small + 1
                        fits <- small <= places
                place <- place + 1
        if fits && place = maxDigits then // the limits are equal, and every digit fits
            total |> Array.map (fun part -> part.ToString "D15") |> String.Concat |> found.Add
        elif fits then
            small <- small - seen[digit]
            for times in seen[digit] .. places - small do
                count[digit] <- times
                add total power[digit] times totals[digit - 1]
                fill (digit - 1) (places - times) place small

    member _.Search(maxLen: int) =
        let zero = Array.zeroCreate<int64> parts
        for p in power do
            p[parts - 1] <- 1L
        for len in 1 .. maxLen do
            length <- len
            for d in 0 .. 9 do
                add zero power[d] d power[d]
            fill 9 length 0 0
        found.Sort StringComparer.Ordinal
        found.ConvertAll(fun text -> text[.. maxDigits - 2].TrimStart '0' + text[maxDigits - 1 ..])

let report (name: string) (search: int -> List<'T>) (maxLen: int) =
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
report "Combinations that still fit" (fun n -> Fitting().Search n) 15
report "Combinations that still fit" (fun n -> Fitting().Search n) 60
