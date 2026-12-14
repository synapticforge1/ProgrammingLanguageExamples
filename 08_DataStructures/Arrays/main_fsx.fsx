// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
let arr = new ResizeArray<int>()
arr.Add(1)
arr.Add(3)
arr.[0] <- 2
printfn "%d" arr.[0]
