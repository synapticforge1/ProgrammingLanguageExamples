// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let d =
    array2D [ [ 0; 1; 2; 3; 4; 5; 6; 7; 8; 9 ]; [ 1; 2; 3; 4; 0; 6; 7; 8; 9; 5 ]
              [ 2; 3; 4; 0; 1; 7; 8; 9; 5; 6 ]; [ 3; 4; 0; 1; 2; 8; 9; 5; 6; 7 ]
              [ 4; 0; 1; 2; 3; 9; 5; 6; 7; 8 ]; [ 5; 9; 8; 7; 6; 0; 4; 3; 2; 1 ]
              [ 6; 5; 9; 8; 7; 1; 0; 4; 3; 2 ]; [ 7; 6; 5; 9; 8; 2; 1; 0; 4; 3 ]
              [ 8; 7; 6; 5; 9; 3; 2; 1; 0; 4 ]; [ 9; 8; 7; 6; 5; 4; 3; 2; 1; 0 ] ]

let inv = [| 0; 4; 3; 2; 1; 5; 6; 7; 8; 9 |]

let p =
    array2D [ [ 0; 1; 2; 3; 4; 5; 6; 7; 8; 9 ]; [ 1; 5; 7; 6; 2; 8; 3; 0; 9; 4 ]
              [ 5; 8; 0; 3; 7; 9; 6; 1; 4; 2 ]; [ 8; 9; 1; 6; 0; 4; 3; 5; 2; 7 ]
              [ 9; 4; 5; 3; 1; 2; 6; 8; 7; 0 ]; [ 4; 2; 8; 6; 5; 7; 3; 9; 0; 1 ]
              [ 2; 7; 9; 3; 8; 0; 6; 4; 1; 5 ]; [ 7; 0; 4; 6; 9; 1; 3; 2; 5; 8 ] ]

let verhoeff (s: string) (validate: bool) (verbose: bool) : int =
    if verbose then
        let t = if validate then "Validation" else "Check digit"
        printfn "\n%s calculations for %s:\n" t s
        printfn " i  ni  p[i,ni]   c"
        printfn "------------------"
    let len = if validate then s.Length - 1 else s.Length
    let mutable c = 0
    for i = len downto 0 do
        let ni = if i = len && not validate then 0 else int s.[i] - int '0'
        assert (ni >= 0 && ni < 10)
        let pi = p.[(len - i) % 8, ni]
        c <- d.[c, pi]
        if verbose then printfn "%2d  %d      %d    %d" (len - i) ni pi c
    if verbose && not validate then printfn "\ninv(%d) = %d" c inv.[c]
    if validate then (if c = 0 then 1 else 0) else inv.[c]

for (i, s) in Array.indexed [| "236"; "12345"; "123456789012" |] do
    let verbose = i < 2
    let c = verhoeff s false verbose
    printfn "\nThe check digit for '%s' is %d." s c
    for j in 0 .. 1 do
        let sc = s + string (if j = 0 then char (c + int '0') else '9')
        let v = verhoeff sc true verbose
        printfn "\nThe validation for '%s' is %s." sc (if v <> 0 then "correct" else "incorrect")
