// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let mutable outCount = 0
let mutable maxOut = -1
let mutable maxTimes : string list = []

for job in File.ReadLines "rsc/mlijobs.txt" do
    outCount <- outCount + (if job.Contains "OUT" then 1 else -1)
    if outCount > maxOut then
        maxOut <- outCount
        maxTimes <- []
    if outCount = maxOut then
        let parts = job.Split([| ' ' |], StringSplitOptions.RemoveEmptyEntries)
        maxTimes <- maxTimes @ [ parts.[3] ]

printfn "Maximum simultaneous license use is %d at the following times:" maxOut
for t in maxTimes do
    printfn "  %s" t
