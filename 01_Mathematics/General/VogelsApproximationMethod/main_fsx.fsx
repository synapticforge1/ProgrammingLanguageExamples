// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let supply = [| 50; 60; 50; 50 |]
let demand = [| 30; 20; 70; 30; 60 |]

let costs =
    array2D [ [ 16; 16; 13; 22; 17 ]
              [ 14; 14; 13; 19; 15 ]
              [ 19; 19; 20; 23; 50 ]
              [ 50; 12; 50; 15; 11 ] ]

let nRows = supply.Length
let nCols = demand.Length

let rowDone = Array.create nRows false
let colDone = Array.create nCols false
let results = Array2D.zeroCreate<int> nRows nCols

// penalty, lowest cost and position of the lowest cost for row or column j
let diff j len isRow =
    let mutable min1 = System.Int32.MaxValue
    let mutable min2 = System.Int32.MaxValue
    let mutable minP = -1
    for i in 0 .. len - 1 do
        if not (if isRow then colDone.[i] else rowDone.[i]) then
            let c = if isRow then costs.[j, i] else costs.[i, j]
            if c < min1 then
                min2 <- min1
                min1 <- c
                minP <- i
            elif c < min2 then
                min2 <- c
    [| min2 - min1; min1; minP |]

let maxPenalty len1 len2 isRow =
    let mutable md = System.Int32.MinValue
    let mutable pc = -1
    let mutable pm = -1
    let mutable mc = -1
    for i in 0 .. len1 - 1 do
        if not (if isRow then rowDone.[i] else colDone.[i]) then
            let res = diff i len2 isRow
            if res.[0] > md then
                md <- res.[0]  // max diff
                pm <- i        // pos of max diff
                mc <- res.[1]  // min cost
                pc <- res.[2]  // pos of min cost
    if isRow then [| pm; pc; mc; md |] else [| pc; pm; mc; md |]

let nextCell () =
    let res1 = maxPenalty nRows nCols true
    let res2 = maxPenalty nCols nRows false
    if res1.[3] = res2.[3] then (if res1.[2] < res2.[2] then res1 else res2)
    elif res1.[3] > res2.[3] then res2
    else res1

let mutable supplyLeft = Array.sum supply
let mutable totalCost = 0
while supplyLeft > 0 do
    let cell = nextCell ()
    let r = cell.[0]
    let c = cell.[1]
    let q = min demand.[c] supply.[r]
    demand.[c] <- demand.[c] - q
    if demand.[c] = 0 then colDone.[c] <- true
    supply.[r] <- supply.[r] - q
    if supply.[r] = 0 then rowDone.[r] <- true
    results.[r, c] <- q
    supplyLeft <- supplyLeft - q
    totalCost <- totalCost + q * costs.[r, c]

printfn "    A   B   C   D   E"
for i in 0 .. nRows - 1 do
    printf "%c" (char (int 'W' + i))
    for j in 0 .. nCols - 1 do
        printf "  %2d" results.[i, j]
    printfn ""
printfn ""
printfn "Total Cost = %d" totalCost
