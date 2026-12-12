// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let mutable grid : byte[] = [||]
let mutable w = 0
let mutable h = 0
let mutable len = 0
let mutable cnt = 0UL
let next : int[] = Array.zeroCreate 4
let dir = [| (0, -1); (-1, 0); (0, 1); (1, 0) |]

let rec walk (y: int) (x: int) : unit =
    if y = 0 || y = h || x = 0 || x = w then
        cnt <- cnt + 2UL
    else
        let t = y * (w + 1) + x
        grid.[t] <- grid.[t] + 1uy
        grid.[len - t] <- grid.[len - t] + 1uy
        for i in 0 .. 3 do
            if grid.[t + next.[i]] = 0uy then
                let (dy, dx) = dir.[i]
                walk (y + dy) (x + dx)
        grid.[t] <- grid.[t] - 1uy
        grid.[len - t] <- grid.[len - t] - 1uy

let rec solve (hh: int) (ww: int) (recur: bool) : uint64 =
    h <- hh
    w <- ww
    if h &&& 1 <> 0 then
        let t = w
        w <- h
        h <- t
    if h &&& 1 <> 0 then 0UL
    elif w = 1 then 1UL
    elif w = 2 then uint64 h
    elif h = 2 then uint64 w
    else
        let cy = h / 2
        let cx = w / 2
        len <- (h + 1) * (w + 1)
        grid <- Array.zeroCreate len
        len <- len - 1
        next.[0] <- -1
        next.[1] <- -w - 1
        next.[2] <- 1
        next.[3] <- w + 1
        if recur then cnt <- 0UL
        for x in cx + 1 .. w - 1 do
            let t = cy * (w + 1) + x
            grid.[t] <- 1uy
            grid.[len - t] <- 1uy
            walk (cy - 1) x
        cnt <- cnt + 1UL
        if h = w then cnt <- cnt * 2UL
        elif (w &&& 1) = 0 && recur then solve w h false |> ignore
        cnt

for y in 1 .. 9 do
    for x in 1 .. y do
        if (x &&& 1) = 0 || (y &&& 1) = 0 then
            printfn "%d x %d: %d" y x (solve y x true)
