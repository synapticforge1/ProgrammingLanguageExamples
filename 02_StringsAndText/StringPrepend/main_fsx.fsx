// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let mutable s = "12345678"
s <- "0" + s
printfn "%s" s
