// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let list (a: int[]) = "[" + String.concat ", " (Array.map string a) + "]"

let show (tower: int[]) =
    let n = tower.Length
    let hl = Array.zeroCreate<int> n
    let hr = Array.zeroCreate<int> n
    let wl = Array.zeroCreate<int> n
    for i in 0 .. n - 1 do
        for k in 0 .. i - 1 do
            hl.[i] <- max hl.[i] tower.[k]
        for k in i + 1 .. n - 1 do
            hr.[i] <- max hr.[i] tower.[k]
        wl.[i] <- max (min hl.[i] hr.[i] - tower.[i]) 0
    printfn "highest_left:   %s" (list hl)
    printfn "highest_right:  %s" (list hr)
    printfn "water_level:    %s" (list wl)
    printfn "tower_level:    %s" (list tower)
    printfn "total_water:    %d\n" (Array.sum wl)

show [| 1; 5; 3; 7; 2 |]
show [| 5; 3; 7; 2; 6; 4; 5; 9; 1; 2 |]
show [| 2; 6; 3; 5; 2; 8; 1; 4; 2; 2; 5; 3; 5; 7; 4; 1 |]
show [| 5; 5; 5; 5 |]
show [| 5; 6; 7; 8 |]
show [| 8; 7; 7; 6 |]
show [| 6; 7; 10; 7; 6 |]
