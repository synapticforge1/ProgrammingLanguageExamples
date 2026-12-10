// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated to write an SVG file instead of using the FlyingFrog library (D16). See ATTRIBUTION.md.
open System.IO
open System.Text

let x = [| 0; 1; 2; 3; 4; 5; 6; 7; 8; 9 |]
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
let y10 = [| 27; 28; 314; 381; 580; 762; 1005; 1300; 1493; 1800 |]

let plot (path: string) =
    let b = StringBuilder()
    let add (s: string) = b.Append(s) |> ignore
    add "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n"
    add "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n"
    add "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n"
    add "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n"
    for xi in x do
        add (sprintf "<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n" (40 + 36 * xi) xi)
    for v in 0 .. 50 .. 200 do
        add (sprintf "<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n" (260 - v * 12 / 10 + 4) v)
    let py i = 260 - (y10.[i] * 12 + 50) / 100
    let pts = x |> Array.mapi (fun i xi -> sprintf "%d,%d" (40 + 36 * xi) (py i))
    add (sprintf "<polyline fill=\"none\" stroke=\"blue\" points=\"%s\"/>\n" (String.concat " " pts))
    x |> Array.iteri (fun i xi ->
        add (sprintf "<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n" (40 + 36 * xi) (py i)))
    add "</svg>\n"
    File.WriteAllText(path, b.ToString(), UTF8Encoding(false))

plot "plot.svg"
printfn "Wrote plot.svg with %d points" x.Length
