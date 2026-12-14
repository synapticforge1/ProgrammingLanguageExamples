// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Collections.Generic
open System.Text

// Compress a string to a list of output symbols.
let compress (uncompressed: string) : List<int> =
    // build the dictionary
    let dictionary = Dictionary<string, int>()
    for i in 0 .. 255 do
        dictionary.Add(string (char i), i)

    let mutable w = ""
    let compressed = List<int>()

    for c in uncompressed do
        let wc = w + string c
        if dictionary.ContainsKey wc then
            w <- wc
        else
            // write w to output
            compressed.Add dictionary.[w]
            // wc is a new sequence; add it to the dictionary
            dictionary.Add(wc, dictionary.Count)
            w <- string c

    // write remaining output if necessary
    if w <> "" then compressed.Add dictionary.[w]
    compressed

// Decompress a list of output symbols to a string.
let decompress (compressed: List<int>) : string =
    // build the dictionary
    let dictionary = Dictionary<int, string>()
    for i in 0 .. 255 do
        dictionary.Add(i, string (char i))

    let mutable w = dictionary.[compressed.[0]]
    let decompressed = StringBuilder(w)

    for j in 1 .. compressed.Count - 1 do
        let k = compressed.[j]
        let entry =
            if dictionary.ContainsKey k then dictionary.[k]
            elif k = dictionary.Count then w + string w.[0]
            else failwithf "Bad compressed k: %d" k
        decompressed.Append entry |> ignore

        // new sequence; add it to the dictionary
        dictionary.Add(dictionary.Count, w + string entry.[0])

        w <- entry

    decompressed.ToString()

let compressed = compress "TOBEORNOTTOBEORTOBEORNOT"
printfn "[%s]" (System.String.Join(", ", compressed))
printfn "%s" (decompress compressed)
