// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let dirs = [| (1, 0); (0, 1); (1, 1); (1, -1); (-1, 0); (0, -1); (-1, -1); (-1, 1) |]

let nRows = 10
let nCols = 10
let gridSize = nRows * nCols
let minWords = 25

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
let mutable state = 12345u

// Next pseudo-random integer in 0..n-1.
let rnd (n: int) =
    state <- state * 1664525u + 1013904223u
    int ((state >>> 8) % uint32 n)

let shuffle (a: string[]) =
    for i in a.Length - 1 .. -1 .. 1 do
        let j = rnd (i + 1)
        let t = a.[i]
        a.[i] <- a.[j]
        a.[j] <- t

type Grid() =
    member val NumAttempts = 0 with get, set
    member val Cells : char[,] = Array2D.create nRows nCols ' ' with get
    member val Solutions = ResizeArray<string>() with get

let readWords (filename: string) =
    System.IO.File.ReadAllLines filename
    |> Array.map (fun l -> l.Trim().ToLowerInvariant())
    |> Array.filter (fun w -> w.Length >= 3 && w.Length <= nCols && w |> Seq.forall (fun ch -> ch >= 'a' && ch <= 'z'))

let placeMessage (grid: Grid) (msg: string) =
    let clean = msg.ToUpperInvariant() |> Seq.filter (fun ch -> ch >= 'A' && ch <= 'Z') |> Seq.toArray
    let m = clean.Length
    if m > 0 && m < gridSize then
        let gapSize = gridSize / m
        for i in 0 .. m - 1 do
            let pos = i * gapSize + rnd (gapSize + 1)
            grid.Cells.[pos / nCols, pos % nCols] <- clean.[i]
        m
    else 0

let tryLocation (grid: Grid) (word: string) (dir: int) (pos: int) =
    let r = pos / nCols
    let c = pos % nCols
    let length = word.Length
    let (dc, dr) = dirs.[dir]

    // check bounds
    if (dc = 1 && length + c > nCols) || (dc = -1 && length - 1 > c)
       || (dr = 1 && length + r > nRows) || (dr = -1 && length - 1 > r) then
        0
    else
        // check cells
        let mutable fits = true
        let mutable rr = r
        let mutable cc = c
        let mutable i = 0
        while fits && i < length do
            let cell = grid.Cells.[rr, cc]
            if cell <> ' ' && cell <> word.[i] then fits <- false
            cc <- cc + dc
            rr <- rr + dr
            i <- i + 1
        if not fits then 0
        else
            // place
            rr <- r
            cc <- c
            let mutable overlaps = 0
            for i in 0 .. length - 1 do
                if grid.Cells.[rr, cc] = word.[i] then overlaps <- overlaps + 1
                else grid.Cells.[rr, cc] <- word.[i]
                if i < length - 1 then
                    cc <- cc + dc
                    rr <- rr + dr
            let placed = length - overlaps
            if placed > 0 then
                grid.Solutions.Add(sprintf "%-10s (%d,%d)(%d,%d)" word c r cc rr)
            placed

let tryPlaceWord (grid: Grid) (word: string) =
    let randDir = rnd dirs.Length
    let randPos = rnd gridSize
    let mutable result = 0
    let mutable d = 0
    while result = 0 && d < dirs.Length do
        let dir = (d + randDir) % dirs.Length
        let mutable p = 0
        while result = 0 && p < gridSize do
            let pos = (p + randPos) % gridSize
            result <- tryLocation grid word dir pos
            p <- p + 1
        d <- d + 1
    result

let createWordSearch (words: string[]) =
    let mutable result : Grid option = None
    let mutable numAttempts = 0
    while result.IsNone && numAttempts < 100 do
        numAttempts <- numAttempts + 1
        shuffle words
        let grid = Grid()
        let messageLen = placeMessage grid "Rosetta Code"
        let target = gridSize - messageLen
        let mutable cellsFilled = 0
        let mutable k = 0
        let mutable stop = false
        while not stop && k < words.Length do
            cellsFilled <- cellsFilled + tryPlaceWord grid words.[k]
            if cellsFilled = target then
                if grid.Solutions.Count >= minWords then
                    grid.NumAttempts <- numAttempts
                    result <- Some grid
                stop <- true // else: grid is full but we didn't pack enough words, start over
            k <- k + 1
    result

let printResult (grid: Grid option) =
    match grid with
    | Some g when g.NumAttempts <> 0 ->
        let size = g.Solutions.Count
        printfn "Attempts: %d" g.NumAttempts
        printfn "Number of words: %d" size
        printfn "\n     0  1  2  3  4  5  6  7  8  9\n"
        for r in 0 .. nRows - 1 do
            printf "%d   " r
            for c in 0 .. nCols - 1 do
                printf " %c " g.Cells.[r, c]
            printfn ""
        printfn ""
        for i in 0 .. 2 .. size - 2 do
            printfn "%s   %s" g.Solutions.[i] g.Solutions.[i + 1]
        if size % 2 = 1 then printfn "%s" g.Solutions.[size - 1]
    | _ -> printfn "No grid to display"

printResult (createWordSearch (readWords "rsc/unixdict.txt"))
