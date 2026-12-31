// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).
open System
open System.Globalization

type Circle = { X: float; Y: float; R: float }

// 14 significant digits ("E13" rounds the exact value, ties to even); "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

// Van der Corput sequence, term n in the given base
let vdc (n0: int64) (b: int) =
    let mutable n = n0
    let mutable v = 0.0
    let mutable denom = 1.0
    while n > 0L do
        denom <- denom * float b
        let rem = n % int64 b
        n <- n / int64 b
        v <- v + float rem / denom
    v

let boundingBox (cs: Circle list) =
    let minx = cs |> List.map (fun c -> c.X - c.R) |> List.reduce min
    let maxx = cs |> List.map (fun c -> c.X + c.R) |> List.reduce max
    let miny = cs |> List.map (fun c -> c.Y - c.R) |> List.reduce min
    let maxy = cs |> List.map (fun c -> c.Y + c.R) |> List.reduce max
    (minx, maxx, miny, maxy)

let circleIsInCircle (c1: Circle) (c2: Circle) =
    let dx = c2.X - c1.X
    let dy = c2.Y - c1.Y
    dx * dx + dy * dy <= (c1.R - c2.R) * (c1.R - c2.R)

let removeCoveredCircles (cs: ResizeArray<Circle>) =
    let mutable i = 0
    while i < cs.Count do
        let mutable j = cs.Count - 1
        while j > i do
            if circleIsInCircle cs.[i] cs.[j] then cs.RemoveAt j
            j <- j - 1
        i <- i + 1

let data =
    [
        { X = 1.6417233788; Y = 1.6121789534; R = 0.0848270516 }
        { X = -1.4944608174; Y = 1.2077959613; R = 1.1039549836 }
        { X = 0.6110294452; Y = -0.6907087527; R = 0.9089162485 }
        { X = 0.3844862411; Y = 0.2923344616; R = 0.2375743054 }
        { X = -0.2495892950; Y = -0.3832854473; R = 1.0845181219 }
        { X = 1.7813504266; Y = 1.6178237031; R = 0.8162655711 }
        { X = -0.1985249206; Y = -0.8343333301; R = 0.0538864941 }
        { X = -1.7011985145; Y = -0.1263820964; R = 0.4776976918 }
        { X = -0.4319462812; Y = 1.4104420482; R = 0.7886291537 }
        { X = 0.2178372997; Y = -0.9499557344; R = 0.0357871187 }
        { X = -0.6294854565; Y = -1.3078893852; R = 0.7653357688 }
        { X = 1.7952608455; Y = 0.6281269104; R = 0.2727652452 }
        { X = 1.4168575317; Y = 1.0683357171; R = 1.1016025378 }
        { X = 1.4637371396; Y = 0.9463877418; R = 1.1846214562 }
        { X = -0.5263668798; Y = 1.7315156631; R = 1.4428514068 }
        { X = -1.2197352481; Y = 0.9144146579; R = 1.0727263474 }
        { X = -0.1389358881; Y = 0.1092805780; R = 0.7350208828 }
        { X = 1.5293954595; Y = 0.0030278255; R = 1.2472867347 }
        { X = -0.5258728625; Y = 1.3782633069; R = 1.3495508831 }
        { X = -0.1403562064; Y = 0.2437382535; R = 1.3804956588 }
        { X = 0.8055826339; Y = -0.0482092025; R = 0.3327165165 }
        { X = -0.6311979224; Y = 0.7184578971; R = 0.2491045282 }
        { X = 1.4685857879; Y = -0.8347049536; R = 1.3670667538 }
        { X = -0.6855727502; Y = 1.6465021616; R = 1.0593087096 }
        { X = 0.0152957411; Y = 0.0638919221; R = 0.9771215985 }
    ]

let circles = ResizeArray<Circle>(data |> List.sortBy (fun c -> -c.R))

printfn "Originally %d circles" circles.Count
let (bx0, bx1, by0, by1) = boundingBox (List.ofSeq circles)
printfn "Bounding box: (%s, %s, %s, %s)" (fmt bx0) (fmt bx1) (fmt by0) (fmt by1)
removeCoveredCircles circles
printfn "  down to %d  due to some being wholly covered by others" circles.Count

let (minx, maxx, miny, maxy) = boundingBox (List.ofSeq circles)
let circles2 = [ for c in circles -> { X = c.X - minx; Y = c.Y - miny; R = c.R * c.R } ]
let scalex = maxx - minx
let scaley = maxy - miny
let mutable pcount = 0L
let mutable inside = 0L
let mutable last = ""
let mutable settled = false

while not settled do
    pcount <- pcount + 1L
    let px = vdc (pcount - 1L) 2 * scalex
    let py = vdc (pcount - 1L) 3 * scaley
    if circles2 |> List.exists (fun c ->
        let dx = px - c.X
        let dy = py - c.Y
        dx * dx + dy * dy <= c.R) then inside <- inside + 1L
    if pcount % 100000L = 0L then
        let area = (float inside / float pcount) * scalex * scaley
        printfn "Points: %8d, Area estimate: %s" pcount (fmt area)
        let cur = area.ToString("F4", CultureInfo.InvariantCulture)
        if cur = last then settled <- true else last <- cur

printfn "The value has settled to %s" last
