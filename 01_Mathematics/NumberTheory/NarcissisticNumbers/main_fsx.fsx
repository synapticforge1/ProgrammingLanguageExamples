// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code F# solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

type Narcissistics(maxLen: int) =
    let power : int64[] = Array.zeroCreate 10
    let dsum : int64[] = Array.zeroCreate (maxLen + 1)
    let count : int[] = Array.zeroCreate 10
    let mutable len = 0
    let results = ResizeArray<int64>()

    member _.MaxLen = maxLen

    member _.CheckPerm() =
        let out : int[] = Array.zeroCreate 10
        let s = dsum.[0].ToString()
        let mutable ok = true
        let mutable i = 0
        while ok && i < s.Length do
            let c = int s.[i] - int '0'
            out.[c] <- out.[c] + 1
            if out.[c] > count.[c] then ok <- false
            i <- i + 1
        if ok && s.Length = len then results.Add dsum.[0]

    member this.Narc2(pos: int, start: int) =
        if pos = 0 then
            this.CheckPerm()
        else
            let mutable d = start
            let mutable go = true
            while go do
                dsum.[pos - 1] <- dsum.[pos] + power.[d]
                count.[d] <- count.[d] + 1
                this.Narc2(pos - 1, d)
                count.[d] <- count.[d] - 1
                if d = 0 then go <- false else d <- d - 1

    member this.Show(n: int) =
        len <- n
        results.Clear()
        for i in 0 .. power.Length - 1 do
            let mutable p = 1L
            for _ in 1 .. n do p <- p * int64 i
            power.[i] <- p
        dsum.[n] <- 0L
        this.Narc2(n, 9)
        results.Sort()
        let output = StringBuilder(sprintf "length %d: " n)
        for r in results do output.Append(r).Append(' ') |> ignore
        Console.WriteLine(output.ToString())

let narc = Narcissistics(8)
for i in 1 .. narc.MaxLen do narc.Show i
