// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Collections.Generic
open System.Globalization
open System.IO
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

// convert a phrase into a count of bigram tokens of its words
let tokenizetext (txt: string) =
    let tokens = Dictionary<string, int>()
    let add (k: string) =
        tokens.[k] <- (match tokens.TryGetValue k with | true, n -> n | _ -> 0) + 1
    for wrd in txt.ToLowerInvariant().Split(' ') do
        let r = wrd.EnumerateRunes() |> Seq.map (fun x -> x.ToString()) |> Array.ofSeq
        if r.Length = 1 then add wrd
        else
            for i in 0 .. r.Length - 2 do
                add (r.[i] + r.[i + 1])
    tokens

// Sorenson-Dice similarity of multisets
let sorensonDice (text1: string) (text2: string) =
    let bc1 = tokenizetext text1
    let bc2 = tokenizetext text2
    let mutable inter = 0
    for KeyValue(k, n) in bc1 do
        match bc2.TryGetValue k with
        | true, m -> inter <- inter + min n m
        | _ -> ()
    2.0 * float inter / float (Seq.sum bc1.Values + Seq.sum bc2.Values)

let alltasks = File.ReadAllText("rsc/tasklist_sorenson.txt", Encoding.UTF8).Split('\n')
let sb = StringBuilder()
for testtext in [ "Primordial primes"; "Sunkist-Giuliani formula"; "Sieve of Euripides"; "Chowder numbers" ] do
    // value descending, ties by task text descending (ordinal)
    let taskvalues =
        alltasks
        |> Array.map (fun t -> (sorensonDice testtext t, t))
        |> Array.sortWith (fun (va, ta) (vb, tb) ->
            let c = compare vb va
            if c <> 0 then c else String.CompareOrdinal(tb, ta))
    sb.Append('\n').Append(testtext).Append(":\n") |> ignore
    for (v, t) in Array.take 5 taskvalues do
        sb.Append("  ").Append(v.ToString("F6", CultureInfo.InvariantCulture)).Append("  ").Append(t).Append('\n') |> ignore
Console.Out.Write(sb.ToString())
