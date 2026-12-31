// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let isPrime (n: int) =
    if n < 2 then false
    elif n % 2 = 0 then n = 2
    elif n % 3 = 0 then n = 3
    else
        let mutable d = 5
        let mutable result = true
        while result && d * d <= n do
            if n % d = 0 then result <- false
            else
                d <- d + 2
                if n % d = 0 then result <- false
                else d <- d + 4
        result

let eligibleDivisors (n: int) : int list =
    if n < 1 then []
    else
        let k = if n % 2 <> 0 then 2 else 1
        let divs = ResizeArray<int>()
        let mutable i = k + 1
        while i * i <= n do
            if n % i = 0 then
                divs.Add i
                let j = n / i
                if j <> i then divs.Add j
            i <- i + k
        divs |> Seq.sort |> List.ofSeq

let sb = StringBuilder()
sb.Append("Calmo numbers under 1,000:\n") |> ignore
sb.Append("Number  Eligible divisors           Partial sums\n") |> ignore
sb.Append("------------------------------------------------\n") |> ignore
for i in 2 .. 999 do
    let ed = eligibleDivisors i
    if not ed.IsEmpty && ed.Length % 3 = 0 then
        let sums = ed |> List.chunkBySize 3 |> List.map List.sum
        if sums |> List.forall isPrime then
            let eds = String.Join(", ", ed)
            let pss = String.Join(", ", sums)
            sb.Append((string i).PadLeft(3)).Append("     [").Append(eds).Append("]  \t[").Append(pss).Append("]\n") |> ignore
Console.Out.Write(sb.ToString())
