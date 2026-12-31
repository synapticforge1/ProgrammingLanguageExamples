// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

let dig = [| "00"; "01"; "10" |]
let dig1 = [| ""; "1"; "10" |]

type Zeckendorf(x: string) =
    let mutable dVal = 0
    let mutable dLen = (x.Length - 1) / 2

    do
        let mutable q = 1
        for i in x.Length - 1 .. -1 .. 0 do
            dVal <- dVal + (int x.[i] - int '0') * q
            q <- q * 2

    member _.DVal with get () = dVal and set v = dVal <- v
    member _.DLen with get () = dLen and set v = dLen <- v

    member private z.A(i: int) : unit =
        if dLen < i then dLen <- i
        match (dVal >>> (i * 2)) &&& 3 with
        | 2 ->
            if ((dVal >>> ((i + 1) * 2)) &&& 1) = 1 then
                dVal <- dVal + (1 <<< (i * 2 + 1))
        | 3 ->
            dVal <- dVal &&& ~~~(3 <<< (i * 2))
            z.B((i + 1) * 2)
            z.A(i + 1)
        | _ -> ()

    member private z.B(pos: int) : unit =
        if pos = 0 then
            z.Inc()
        elif ((dVal >>> pos) &&& 1) = 0 then
            dVal <- dVal + (1 <<< pos)
            z.A(pos / 2)
            if pos > 1 then z.A(pos / 2 - 1)
        else
            dVal <- dVal &&& ~~~(1 <<< pos)
            z.B(pos + 1)
            z.B(pos - (if pos > 1 then 2 else 1))

    member private z.C(pos: int) : unit =
        if ((dVal >>> pos) &&& 1) = 1 then
            dVal <- dVal &&& ~~~(1 <<< pos)
        else
            z.C(pos + 1)
            if pos > 0 then z.B(pos - 1) else z.Inc()

    member z.Inc() : unit =
        dVal <- dVal + 1
        z.A 0

    member z.PlusAssign(z2: Zeckendorf) =
        let v = z2.DVal
        for gn in 0 .. (z2.DLen + 1) * 2 - 1 do
            if ((v >>> gn) &&& 1) = 1 then z.B gn

    member z.MinusAssign(z2: Zeckendorf) =
        let v = z2.DVal
        for gn in 0 .. (z2.DLen + 1) * 2 - 1 do
            if ((v >>> gn) &&& 1) = 1 then z.C gn
        while dLen > 0 && ((dVal >>> (dLen * 2)) &&& 3) = 0 do
            dLen <- dLen - 1

    member z.TimesAssign(z2: Zeckendorf) =
        let mutable na = z2.Copy()
        let nb = z2.Copy()
        let nr = Zeckendorf "0"
        for i in 0 .. (dLen + 1) * 2 do
            if ((dVal >>> i) &&& 1) > 0 then nr.PlusAssign nb
            let nt = nb.Copy()
            nb.PlusAssign na
            na <- nt
        dVal <- nr.DVal
        dLen <- nr.DLen

    member _.Copy() : Zeckendorf =
        let z = Zeckendorf "0"
        z.DVal <- dVal
        z.DLen <- dLen
        z

    override _.ToString() =
        if dVal = 0 then
            "0"
        else
            let sb = StringBuilder(dig1.[(dVal >>> (dLen * 2)) &&& 3])
            for i in dLen - 1 .. -1 .. 0 do
                sb.Append(dig.[(dVal >>> (i * 2)) &&& 3]) |> ignore
            sb.ToString()

printfn "Addition:"
let g = Zeckendorf "10"
for x in [ "10"; "10"; "1001"; "1000"; "10101" ] do
    g.PlusAssign(Zeckendorf x)
    printfn "%O" g

printfn "\nSubtraction:"
let s1 = Zeckendorf "1000"
s1.MinusAssign(Zeckendorf "101")
printfn "%O" s1
let s2 = Zeckendorf "10101010"
s2.MinusAssign(Zeckendorf "1010101")
printfn "%O" s2

printfn "\nMultiplication:"
let m1 = Zeckendorf "1001"
m1.TimesAssign(Zeckendorf "101")
printfn "%O" m1
let m2 = Zeckendorf "101010"
m2.PlusAssign(Zeckendorf "101")
printfn "%O" m2
