// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
open System
open System.Numerics

let pow10 (n: int) : bigint = BigInteger.Pow(10I, n)

// num / den with 16 decimals, half up
let ratio16 (num: bigint) (den: bigint) : string =
    let neg = num.Sign * den.Sign < 0
    let d = BigInteger.Abs den
    let q = (BigInteger.Abs num * pow10 16 * 2I + d) / (d * 2I)
    let t = q.ToString().PadLeft(17, '0')
    (if neg && not q.IsZero then "-" else "") + t.Substring(0, t.Length - 16) + "." + t.Substring(t.Length - 16)

let wrongConvergence () =
    // v(n) = N(n) / N(n-1) with N(k+1) = 111 N(k) - 1130 N(k-1) + 3000 N(k-2): the same sequence, in exact integers
    let nn = Array.create 101 0I
    nn.[0] <- 1I
    nn.[1] <- 2I
    nn.[2] <- -8I
    for k in 3 .. 100 do
        nn.[k] <- 111I * nn.[k - 1] - 1130I * nn.[k - 2] + 3000I * nn.[k - 3]
    for n in [ 3; 4; 5; 6; 7; 8; 20; 30; 50; 100 ] do
        printfn "%4d -> %s" n (ratio16 nn.[n] nn.[n - 1])
    printfn ""

let e = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

// value = m / 10^s, rounded to 500 significant digits, half to even
let rec round500 (m: bigint) (s: int) : bigint * int =
    let mag = BigInteger.Abs m
    let d = mag.ToString().Length
    if d <= 500 then (m, s)
    else
        let k = d - 500
        let p = pow10 k
        let mutable r = 0I
        let mutable q = BigInteger.DivRem(mag, p, &r)
        let c = compare (r * 2I) p
        if c > 0 || (c = 0 && not q.IsEven) then q <- q + 1I
        round500 (if m.Sign < 0 then -q else q) (s - k)

let balance (years: int) : string =
    let digits = e.Replace(".", "")
    let s0 = digits.Length - 1
    let mutable (m, s) = round500 (BigInteger.Parse digits - pow10 s0) s0
    for year in 1 .. years do
        let (m1, s1) = round500 (m * bigint year) s
        let (m2, s2) = round500 (m1 - pow10 s1) s1
        m <- m2
        s <- s2
    ratio16 m (pow10 s)

let chaoticBankSociety () =
    printfn "Bank balance after 25 years =  %s" (balance 25)
    printfn ""
    for year in 200 .. 5 .. 255 do
        printfn "%d -> %s" year (balance year)
    printfn ""

let siegfriedRump () =
    let a = 77617I
    let b = 33096I
    let a2 = a * a
    let b2 = b * b
    let b4 = b2 * b2
    let b6 = b4 * b2
    let b8 = b4 * b4
    // 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4
    let clause1 = b6 * 1335I / 4I
    let clause2 = a2 * (11I * a2 * b2 - b6 - 121I * b4 - 2I)
    let clause3 = b8 * 11I / 2I
    let twoB = 2I * b
    // the three integer clauses plus a / (2b), over the denominator 2b
    let num = (clause1 + clause2 + clause3) * twoB + a
    printfn "rump(77617, 33096) =  %s" (ratio16 num twoB)

wrongConvergence ()
chaoticBankSociety ()
siegfriedRump ()
