// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let subleq (mem: int[]) =
    let mutable ip = 0
    while ip >= 0 do
        let a = mem.[ip]
        let b = mem.[ip + 1]
        if a = -1 then
            mem.[b] <- Console.Read()
            ip <- ip + 3
        elif b = -1 then
            Console.Write(char mem.[a])
            ip <- ip + 3
        else
            mem.[b] <- mem.[b] - mem.[a]
            if mem.[b] <= 0 then ip <- mem.[ip + 2] else ip <- ip + 3

// rsc/subleqCode.txt: the number of words, then the words
let words = File.ReadAllText("rsc/subleqCode.txt").Split([| ' '; '\t'; '\r'; '\n' |], StringSplitOptions.RemoveEmptyEntries)
subleq (words |> Array.skip 1 |> Array.map int)
