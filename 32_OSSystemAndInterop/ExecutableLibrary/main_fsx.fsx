// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
open System

// ---- the library ----
let hailstone (start: int64) : int64 list =
    let rec go n acc =
        if n = 1L then List.rev (n :: acc)
        else go (if n &&& 1L = 1L then 3L * n + 1L else n / 2L) (n :: acc)
    go start []

let list (a: int64 list) = "[" + String.Join(", ", a) + "]"

// The library's own demo.
let libraryMain () =
    let h = hailstone 27L
    printfn "hailstone(27) has %d elements, starts with %s and ends with %s." h.Length (list (List.take 4 h)) (list (List.skip (h.Length - 4) h))
    let mutable maxLen = 0
    let mutable maxN = 0L
    for i in 1L .. 99999L do
        let len = (hailstone i).Length
        if len > maxLen then
            maxLen <- len
            maxN <- i
    printfn "Maximum length %d was found for hailstone(%d) for numbers <100,000" maxLen maxN

// ---- the client ----
libraryMain ()

let upto = 100000L
let freq = Collections.Generic.Dictionary<int, int>()
for n in 1L .. upto - 1L do
    let len = (hailstone n).Length
    freq.[len] <- (match freq.TryGetValue len with | true, c -> c + 1 | _ -> 1)
let mutable bestLen = 0
let mutable best = 0
for kv in freq do
    if kv.Value > best then
        best <- kv.Value
        bestLen <- kv.Key
printfn "The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times." upto bestLen best
