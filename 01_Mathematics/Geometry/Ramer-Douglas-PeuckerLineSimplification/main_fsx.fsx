// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// Whole numbers print without ".0", like main_py.py's json.dumps; "R" gives the shortest form (-0.1).
let fmt (v: float) =
    if v = Math.Floor v then (int64 v).ToString() else v.ToString("R", CultureInfo.InvariantCulture)

let perpendicularDistance (point: float[]) (start: float[]) (finish: float[]) =
    let dx = finish.[0] - start.[0]
    let dy = finish.[1] - start.[1]
    let mag = sqrt (dx * dx + dy * dy)
    if mag > 0.0 then abs ((point.[1] - start.[1]) * dx - (point.[0] - start.[0]) * dy) / mag else 0.0

// Returns the indices of the points kept between start and finish.
let rec simplifyDp (coords: float[][]) start finish tolerance : int list =
    let mutable maxDistance = 0.0
    let mutable index = 0
    for i in start + 1 .. finish - 1 do
        let d = perpendicularDistance coords.[i] coords.[start] coords.[finish]
        if d > maxDistance then
            maxDistance <- d
            index <- i
    if maxDistance > tolerance then
        let r1 = simplifyDp coords start index tolerance
        let r2 = simplifyDp coords index finish tolerance
        // combine, removing the duplicate middle point
        (List.take (r1.Length - 1) r1) @ r2
    else
        [ start; finish ]

let coords =
    [| [| 0.0; 0.0 |]; [| 1.0; 0.1 |]; [| 2.0; -0.1 |]; [| 3.0; 5.0 |]; [| 4.0; 6.0 |]
       [| 5.0; 7.0 |]; [| 6.0; 8.1 |]; [| 7.0; 9.0 |]; [| 8.0; 9.0 |]; [| 9.0; 9.0 |] |]

let kept = simplifyDp coords 0 (coords.Length - 1) 1.0
let parts = kept |> List.map (fun i -> sprintf "[%s, %s]" (fmt coords.[i].[0]) (fmt coords.[i].[1]))
printfn "LineString [%s]" (String.Join(", ", parts))
