// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Collections.Generic

// OrderedDictionary iterates in insertion order.
let myDict = OrderedDictionary<string, int>()
myDict["hello"] <- 13
myDict["world"] <- 31
myDict["!"] <- 71

// iterating over key-value pairs:
for kvp in myDict do
    printfn "key = %s, value = %d" kvp.Key kvp.Value

// iterating over keys:
for key in myDict.Keys do
    printfn "key = %s" key
for key in myDict.Keys do
    printfn "key = %s" key

// iterating over values:
for value in myDict.Values do
    printfn "value = %d" value
