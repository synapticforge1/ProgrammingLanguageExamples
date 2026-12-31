// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Gibbons' unbounded spigot with arbitrary-precision integers (F# bigint).
let mutable q = 1I
let mutable r = 0I
let mutable t = 1I
let mutable k = 1I
let mutable n = 3I
let mutable l = 3I
let sb = System.Text.StringBuilder()
let mutable count = 0
while count < 1000 do
    if 4I * q + r - t < n * t then
        sb.Append(n.ToString()) |> ignore
        count <- count + 1
        if count % 40 = 0 then sb.Append('\n') |> ignore
        let nr = 10I * (r - n * t)
        n <- (10I * (3I * q + r)) / t - 10I * n
        q <- q * 10I
        r <- nr
    else
        let nr = (2I * q + r) * l
        let nn = (q * (7I * k) + 2I + (r * l)) / (t * l)
        q <- q * k
        t <- t * l
        l <- l + 2I
        k <- k + 1I
        n <- nn
        r <- nr
System.Console.Out.Write(sb.ToString())
