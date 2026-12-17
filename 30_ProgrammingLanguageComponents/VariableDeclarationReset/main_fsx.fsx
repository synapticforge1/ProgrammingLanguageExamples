// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = [| 1; 2; 2; 3; 4; 4; 5 |]

// There is no output as 'prev' is created anew each time
// around the loop and set to zero.
for i in 0 .. s.Length - 1 do
    let curr = s[i]
    let mutable prev = 0
    if i > 0 && curr = prev then
        printfn "%d" i
    prev <- curr

// Now 'prev' is created only once and reassigned
// each time around the loop producing the desired output.
let mutable prev = 0
for i in 0 .. s.Length - 1 do
    let curr = s[i]
    if i > 0 && curr = prev then
        printfn "%d" i
    prev <- curr
