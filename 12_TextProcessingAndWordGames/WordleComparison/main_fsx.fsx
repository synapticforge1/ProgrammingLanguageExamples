// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
let wordle (answer: int[]) (guess: int[]) : int[] =
    let n = guess.Length
    let answerCopy = Array.copy answer
    let result = Array.zeroCreate<int> n
    for i in 0 .. n - 1 do
        if guess.[i] = answerCopy.[i] then
            answerCopy.[i] <- 0
            result.[i] <- 2
    for i in 0 .. n - 1 do
        if result.[i] <> 2 then
            let mutable j = 0
            while j < n do
                if answerCopy.[j] = guess.[i] then
                    answerCopy.[j] <- 0
                    result.[i] <- 1
                    j <- n
                else
                    j <- j + 1
    result

// Code points, so that a character outside the BMP would still count as one.
let codePoints (s: string) : int[] =
    s.EnumerateRunes() |> Seq.map (fun r -> r.Value) |> Seq.toArray

let names = [| "gray"; "amber"; "green" |]
let pairs =
    [ "ALLOW", "LOLLY"
      "CHANT", "LATTE"
      "ROBIN", "ALERT"
      "ROBIN", "SONIC"
      "ROBIN", "ROBIN"
      "BULLY", "LOLLY"
      "ADAPT", "S\u00C5L\u00C5D"
      "Ukraine", "Ukra\u00EDne"
      "BBAAB", "BBBBBAA"
      "BBAABBB", "AABBBAA" ]

let out = Console.OpenStandardOutput()
let print (s: string) =
    let bytes = Text.UTF8Encoding(false).GetBytes(s)
    out.Write(bytes, 0, bytes.Length)

print "Target -> Guess -> Scores\n\n"
for (target, guess) in pairs do
    let a = codePoints target
    let g = codePoints guess
    if a.Length <> 5 then
        print (sprintf "%s: Expected 5 character target.\n" target)
    elif g.Length <> 5 then
        print (sprintf "%s: Expected 5 character guess.\n" guess)
    else
        let res = wordle a g
        let nums = res |> Array.map string |> String.concat ", "
        let words = res |> Array.map (fun r -> names.[r]) |> String.concat " "
        print (sprintf "%s -> %s -> [%s] -> %s\n" target guess nums words)
out.Flush()
