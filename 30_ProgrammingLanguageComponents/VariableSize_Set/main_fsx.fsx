// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no single-precision complex type: a struct pair of float32 stands in for it.
open System.Numerics
open System.Runtime.CompilerServices

printfn "i: %d bytes" (sizeof<int>)
printfn "r: %d bytes" (sizeof<char>)
printfn "f: %d bytes" (sizeof<float>)
printfn "c: %d bytes" (Unsafe.SizeOf<Complex>())
printfn "iMin: %d bytes" (sizeof<sbyte>)
printfn "rMin: %d bytes" (sizeof<byte>)
printfn "fMin: %d bytes" (sizeof<float32>)
printfn "cMin: %d bytes" (Unsafe.SizeOf<struct (float32 * float32)>())
