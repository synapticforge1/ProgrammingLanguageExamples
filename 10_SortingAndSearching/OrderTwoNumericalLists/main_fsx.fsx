// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let cmp (a: int[]) (b: int[]) =
    let n = min a.Length b.Length
    let mutable i = 0
    let mutable r = 0
    while r = 0 && i < n do
        if a.[i] <> b.[i] then r <- (if a.[i] > b.[i] then 1 else -1)
        i <- i + 1
    if r <> 0 then r else compare a.Length b.Length

let lists =
    [| [| 1; 2; 3; 4; 5 |]
       [| 1; 2; 1; 5; 2; 2 |]
       [| 1; 2; 1; 5; 2 |]
       [| 1; 2; 1; 5; 2 |]
       [| 1; 2; 1; 3; 2 |]
       [| 1; 2; 0; 4; 4; 0; 0; 0 |]
       [| 1; 2; 0; 4; 4; 1; 0; 0 |] |]

for i in 0 .. lists.Length - 1 do
    printfn "list%d : [%s]" (i + 1) (System.String.Join(", ", lists.[i]))
printfn ""
for i in 0 .. lists.Length - 2 do
    printfn "list%d > list%d = %s" (i + 1) (i + 2) (if cmp lists.[i] lists.[i + 1] > 0 then "True" else "False")
