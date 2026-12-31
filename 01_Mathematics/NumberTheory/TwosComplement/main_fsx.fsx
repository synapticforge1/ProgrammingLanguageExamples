// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let bits (x: uint32) = Convert.ToString(int64 x, 2).PadLeft(32, '0')

for n in [ 0; 1; -1; 42; -42; 2147483647; Int32.MinValue ] do
    let b = uint32 n
    let plusOne = ~~~b + 1u
    printfn "n=%d bits=%s flipped=%s plus_one=%s result=%d" n (bits b) (bits (~~~b)) (bits plusOne) (int plusOne)
