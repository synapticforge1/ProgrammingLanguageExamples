// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Runtime.InteropServices

// unmanaged heap block, like malloc
let mutable p = Marshal.AllocHGlobal(10 * 4)
let mutable sum = 0
for i in 0 .. 9 do
    Marshal.WriteInt32(p, i * 4, i * i)
    sum <- sum + Marshal.ReadInt32(p, i * 4)
printfn "heap: 10 ints filled with i*i, sum = %d" sum

p <- Marshal.ReAllocHGlobal(p, nativeint (11 * 4))
Marshal.WriteInt32(p, 10 * 4, 100)
sum <- 0
for i in 0 .. 10 do
    sum <- sum + Marshal.ReadInt32(p, i * 4)
printfn "heap: grown to 11 ints, last = %d, sum = %d" (Marshal.ReadInt32(p, 10 * 4)) sum

let zeroed : int[] = Array.zeroCreate 10 // managed heap, zeroed
printfn "heap: zeroed 10 ints, sum = %d" (Array.sum zeroed)

let onstack = Array.init 10 (fun i -> i * 3) // F# has no stack arrays in script code; a local value stands in
printfn "stack: 10 ints filled with i*3, sum = %d" (Array.sum onstack)

Marshal.FreeHGlobal p
printfn "released"
