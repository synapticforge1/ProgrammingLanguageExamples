// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// bigint.ModPow is Python's three-argument pow.
let legendre (a: bigint) (p: bigint) = bigint.ModPow(a, (p - 1I) / 2I, p)

let tonelli (n: bigint) (p: bigint) : bigint =
    if legendre n p <> 1I then failwith "not a square (mod p)"
    let mutable q = p - 1I
    let mutable s = 0
    while q % 2I = 0I do
        q <- q / 2I
        s <- s + 1
    if s = 1 then
        bigint.ModPow(n, (p + 1I) / 4I, p)
    else
        let mutable z = 2I
        while legendre z p <> p - 1I do
            z <- z + 1I
        let mutable c = bigint.ModPow(z, q, p)
        let mutable r = bigint.ModPow(n, (q + 1I) / 2I, p)
        let mutable t = bigint.ModPow(n, q, p)
        let mutable m = s
        while (t - 1I) % p <> 0I do
            let mutable t2 = (t * t) % p
            let mutable i = 1
            while i < m && (t2 - 1I) % p <> 0I do
                t2 <- (t2 * t2) % p
                i <- i + 1
            let b = bigint.ModPow(c, 1I <<< (m - i - 1), p)
            r <- (r * b) % p
            c <- (b * b) % p
            t <- (t * c) % p
            m <- i
        r

let ttest =
    [ (10I, 13I); (56I, 101I); (1030I, 10009I); (44402I, 100049I)
      (665820697I, 1000000009I); (881398088036I, 1000000000039I)
      (41660815127637347468140745042827704103445750172002I, bigint.Pow(10I, 50) + 577I) ]

for (n, p) in ttest do
    let r = tonelli n p
    if (r * r - n) % p <> 0I then failwith "assertion failed"
    printfn "n = %O p = %O" n p
    printfn "\t  roots : %O %O" r (p - r)
