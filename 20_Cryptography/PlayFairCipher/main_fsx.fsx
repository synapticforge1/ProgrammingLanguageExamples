// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

type PlayfairOption =
    | NoQ
    | IEqualsJ

type Playfair(keyword: string, pfo: PlayfairOption) =
    let table : char[,] = Array2D.create 5 5 ' '
    do
        // Build table.
        let used = Array.create 26 false
        if pfo = NoQ then used.[16] <- true // Q used
        else used.[9] <- true // J used
        let alphabet = keyword.ToUpperInvariant() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        let mutable n = 0
        for c in alphabet do
            if c >= 'A' && c <= 'Z' && n < 25 then
                let d = int c - 65
                if not used.[d] then
                    table.[n / 5, n % 5] <- c
                    used.[d] <- true
                    n <- n + 1

    member _.GetCleanText(plainText: string) : string =
        let clean = StringBuilder()
        let mutable prev = '\000'
        for raw in plainText.ToUpperInvariant() do
            let mutable next = raw
            if not (next < 'A' || next > 'Z' || (next = 'Q' && pfo = NoQ)) then
                if next = 'J' && pfo = IEqualsJ then next <- 'I'
                if next = prev then clean.Append('X') |> ignore
                clean.Append(next) |> ignore
                prev <- next
        if clean.Length % 2 = 1 then
            // Dangling letter at end so add another letter to complete digram.
            clean.Append(if clean.[clean.Length - 1] <> 'X' then 'X' else 'Z') |> ignore
        clean.ToString()

    member _.FindChar(c: char) : int * int =
        let mutable res = (-1, -1)
        for i in 0 .. 4 do
            for j in 0 .. 4 do
                if table.[i, j] = c then res <- (i, j)
        res

    member this.Encode(plainText: string) : string =
        let clean = this.GetCleanText plainText
        let cipher = StringBuilder()
        let l = clean.Length
        for i in 0 .. 2 .. l - 1 do
            let (row1, col1) = this.FindChar clean.[i]
            let (row2, col2) = this.FindChar clean.[i + 1]
            if row1 = row2 then
                cipher.Append(table.[row1, (col1 + 1) % 5]).Append(table.[row2, (col2 + 1) % 5]) |> ignore
            elif col1 = col2 then
                cipher.Append(table.[(row1 + 1) % 5, col1]).Append(table.[(row2 + 1) % 5, col2]) |> ignore
            else
                cipher.Append(table.[row1, col2]).Append(table.[row2, col1]) |> ignore
            if i < l - 2 then cipher.Append(' ') |> ignore
        cipher.ToString()

    member this.Decode(cipherText: string) : string =
        let decoded = StringBuilder()
        let l = cipherText.Length
        // cipherText will include spaces so we need to skip them.
        for i in 0 .. 3 .. l - 1 do
            let (row1, col1) = this.FindChar cipherText.[i]
            let (row2, col2) = this.FindChar cipherText.[i + 1]
            if row1 = row2 then
                decoded.Append(table.[row1, (col1 + 4) % 5]).Append(table.[row2, (col2 + 4) % 5]) |> ignore
            elif col1 = col2 then
                decoded.Append(table.[(row1 + 4) % 5, col1]).Append(table.[(row2 + 4) % 5, col2]) |> ignore
            else
                decoded.Append(table.[row1, col2]).Append(table.[row2, col1]) |> ignore
            if i < l - 3 then decoded.Append(' ') |> ignore
        decoded.ToString()

    member _.PrintTable() =
        printfn "The table to be used is :\n"
        for i in 0 .. 4 do
            printfn "%s" (System.String.Join(" ", [ for j in 0 .. 4 -> string table.[i, j] ]))

// Fixed input (the task's example); J = I.
let pf = Playfair("Playfair example", IEqualsJ)
pf.PrintTable()
let encoded = pf.Encode "Hide the gold in...the TREESTUMP!!!"
printfn "\nEncoded text is : %s" encoded
printfn "Decoded text is : %s" (pf.Decode encoded)
