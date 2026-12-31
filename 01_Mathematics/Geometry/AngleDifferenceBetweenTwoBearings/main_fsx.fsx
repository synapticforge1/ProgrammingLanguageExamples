// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
open System
open System.Globalization
open System.Text

let deltaBearing (b1:double) (b2:double) =
    let r = (b2 - b1) % 360.0
    if r >= 180.0 then
        r - 360.0
    elif r < -180.0 then
        r + 360.0
    else
        r

let fmt (x: double) = x.ToString("F11", CultureInfo.InvariantCulture).PadLeft(19)

Console.OutputEncoding <- UTF8Encoding(false)
let dataSet = [
    (20.0, 45.0)
    (-45.0, 45.0)
    (-85.0, 90.0)
    (-95.0, 90.0)
    (-45.0, 125.0)
    (-45.0, 145.0)
    (29.4803, -88.6381)
    (-78.3251, -159.036)
    (-70099.74233810938, 29840.67437876723)
    (-165313.6666297357, 33693.9894517456)
    (1174.8380510598456, -154146.66490124757)
    (60175.77306795546, 42213.07192354373) ]
printfn ".-------- b1 --------.-------- b2 --------.-------- db --------.\n%s" (String.Join("\n", dataSet |> List.map (fun (a, b) -> "| " + fmt a + "| " + fmt b + "| " + fmt (deltaBearing a b) + "|")))
