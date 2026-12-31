// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The %A printing is replaced by a show function that prints whole numbers like main_py.py.
let dot (ax, ay, az) (bx, by, bz) =
    ax * bx + ay * by + az * bz

let cross (ax, ay, az) (bx, by, bz) =
    (ay*bz - az*by, az*bx - ax*bz, ax*by - ay*bx)

let scalTrip a b c =
    dot a (cross b c)

let vecTrip a b c =
    cross a (cross b c)

let show (x: float, y: float, z: float) =
    sprintf "(%d, %d, %d)" (int64 x) (int64 y) (int64 z)

let a = (3.0, 4.0, 5.0)
let b = (4.0, 3.0, 5.0)
let c = (-5.0, -12.0, -13.0)
printfn "a = %s;  b = %s;  c = %s" (show a) (show b) (show c)
printfn "a . b = %d" (int64 (dot a b))
printfn "a x b = %s" (show (cross a b))
printfn "a . (b x c) = %d" (int64 (scalTrip a b c))
printfn "a x (b x c) = %s" (show (vecTrip a b c))
