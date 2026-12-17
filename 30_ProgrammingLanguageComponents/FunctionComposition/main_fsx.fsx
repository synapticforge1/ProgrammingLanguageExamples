// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let compose f g x = f (g x)

let sin_asin = compose sin asin
let cos_acos = compose cos acos
let cube_root = compose (fun x -> x ** 3.0) (fun x -> x ** (1.0 / 3.0))
let fs : (float -> float) list = [ sin_asin; cos_acos; cube_root ]
printfn "[%s]" (fs |> List.map (fun f -> (f 0.5).ToString("G14", System.Globalization.CultureInfo.InvariantCulture)) |> String.concat ", ")
