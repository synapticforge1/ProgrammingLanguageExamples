// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
let nsieve (n: int) =
    let mutable count = 0
    let flags = Array.zeroCreate<bool> n
    for i in 2 .. n - 1 do
        if not flags.[i] then
            count <- count + 1
            let mutable j = i <<< 1
            while j < n do
                flags.[j] <- true
                j <- j + i
    printfn "Primes up to %8d %8d" n count

let args = fsi.CommandLineArgs
let n = if args.Length > 1 then int args.[1] else 4
for i in 0 .. 2 do
    nsieve (10000 <<< (n - i))
