// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.IO

let frequency : int[] = Array.zeroCreate 26

for b in File.ReadAllBytes("rsc/unixdict.txt") do
    let c = char b
    if c >= 'a' && c <= 'z' then
        frequency.[int c - int 'a'] <- frequency.[int c - int 'a'] + 1
    elif c >= 'A' && c <= 'Z' then
        frequency.[int c - int 'A'] <- frequency.[int c - int 'A'] + 1

for i in 0 .. 25 do
    printfn "%c=%d" (char (int 'a' + i)) frequency.[i]
