// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

printfn "int: %d" sizeof<int>
printfn "byte: %d" sizeof<byte>
printfn "int16: %d" sizeof<int16>
printfn "int64: %d" sizeof<int64>
printfn "float32: %d" sizeof<float32>
printfn "float: %d" sizeof<float>
printfn "decimal: %d" sizeof<decimal>
printfn "char: %d" sizeof<char>
printfn "bool: %d" sizeof<bool>
printfn "nativeint: %d" IntPtr.Size
