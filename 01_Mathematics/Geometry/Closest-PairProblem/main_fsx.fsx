// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code F# solution is a divide-and-conquer search over random float32 points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
open System
open System.Collections.Generic
open System.Globalization
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

[<AllowNullLiteral>]
type XY(x: float, y: float) =
    member _.X = x
    member _.Y = y
    member val Key = 0L with get, set

let distance (p1: XY) (p2: XY) =
    let dx = p2.X - p1.X
    let dy = p2.Y - p1.Y
    sqrt (dx * dx + dy * dy)

let closestPair (input: XY list) =
    if input.Length < 2 then failwith "2 points required"
    let mutable s = List<XY>(input)
    let scale = 100.0
    let mutable dxi = 0.0
    let mutable j = 1L
    let mutable fin = false
    while not fin do
        let rp = int (j % int64 s.Count)
        let xi = s.[rp]
        dxi <- 2.0 * scale
        for p in 0 .. s.Count - 1 do
            if p <> rp then
                let dq = distance xi s.[p]
                if dq < dxi then dxi <- dq
        let invB = 3.0 / dxi
        let mx = int64 (scale * invB) + 1L
        let hm = Dictionary<int64, int>()
        for p in s do
            let key = int64 (p.X * invB) * mx + int64 (p.Y * invB)
            p.Key <- key
            hm.[key] <- (match hm.TryGetValue key with | true, v -> v | _ -> 0) + 1
        let s2 = List<XY>()
        let nx = [| -mx - 1L; -mx; -mx + 1L; -1L; 0L; 1L; mx - 1L; mx; mx + 1L |]
        for p in s do
            let mutable nn = 0
            let mutable k = 0
            while k < 9 && nn <= 1 do
                nn <- nn + (match hm.TryGetValue (p.Key + nx.[k]) with | true, v -> v | _ -> 0)
                if nn > 1 then s2.Add p
                k <- k + 1
        if s2.Count = 0 then fin <- true
        else
            s <- s2
            j <- j + 1L
    let invB2 = 1.0 / dxi
    let mx2 = int64 (scale * invB2) + 1L
    let hm2 = Dictionary<int64, List<int>>()
    for i in 0 .. s.Count - 1 do
        let p = s.[i]
        let key = int64 (p.X * invB2) * mx2 + int64 (p.Y * invB2)
        p.Key <- key
        if not (hm2.ContainsKey key) then hm2.[key] <- List<int>()
        hm2.[key].Add i
    let mutable min = scale * 2.0
    let mutable best : (XY * XY) option = None
    let nx2 = [| -mx2 - 1L; -mx2; -mx2 + 1L; -1L; 0L; 1L; mx2 - 1L; mx2; mx2 + 1L |]
    for ip in 0 .. s.Count - 1 do
        let p = s.[ip]
        for ofs in nx2 do
            match hm2.TryGetValue (p.Key + ofs) with
            | true, cell ->
                for iq in cell do
                    if ip <> iq then
                        let d1 = distance p s.[iq]
                        if d1 < min then
                            min <- d1
                            best <- Some (p, s.[iq])
            | _ -> ()
    best

let mutable state = 1L
let coord () =
    state <- state * 48271L % 2147483647L
    float (state % 100000000L) / 1e6

let n = 20000
let points =
    [ for _ in 1 .. n do
        let x = coord ()
        let y = coord ()
        yield XY(x, y) ]
match closestPair points with
| Some (p1, p2) ->
    let ci = CultureInfo.InvariantCulture
    printfn "Point 1: {X: %s, Y: %s}" (p1.X.ToString("F6", ci)) (p1.Y.ToString("F6", ci))
    printfn "Point 2: {X: %s, Y: %s}" (p2.X.ToString("F6", ci)) (p2.Y.ToString("F6", ci))
    printfn "Distance: %s" ((distance p1 p2).ToString("F10", ci))
| None -> ()
