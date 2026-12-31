// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let K = 7.8e9
let n0 = 27.0
let actual = [|
    27.0; 27.0; 27.0; 44.0; 44.0; 59.0; 59.0; 59.0; 59.0; 59.0; 59.0; 59.0; 59.0; 60.0; 60.0
    61.0; 61.0; 66.0; 83.0; 219.0; 239.0; 392.0; 534.0; 631.0; 897.0; 1350.0; 2023.0; 2820.0
    4587.0; 6067.0; 7823.0; 9826.0; 11946.0; 14554.0; 17372.0; 20615.0; 24522.0; 28273.0
    31491.0; 34933.0; 37552.0; 40540.0; 43105.0; 45177.0; 60328.0; 64543.0; 67103.0
    69265.0; 71332.0; 73327.0; 75191.0; 75723.0; 76719.0; 77804.0; 78812.0; 79339.0
    80132.0; 80995.0; 82101.0; 83365.0; 85203.0; 87024.0; 89068.0; 90664.0; 93077.0
    95316.0; 98172.0; 102133.0; 105824.0; 109695.0; 114232.0; 118610.0; 125497.0
    133852.0; 143227.0; 151367.0; 167418.0; 180096.0; 194836.0; 213150.0; 242364.0
    271106.0; 305117.0; 338133.0; 377918.0; 416845.0; 468049.0; 527767.0; 591704.0
    656866.0; 715353.0; 777796.0; 851308.0; 928436.0; 1000249.0; 1082054.0; 1174652.0
|]

let guessAt (r: float) i =
    let eri = exp (r * float i)
    (n0 * eri) / (1.0 + n0 * (eri - 1.0) / K)

let f r =
    actual |> Array.mapi (fun i count -> (guessAt r i - count) ** 2.0) |> Array.sum

let solve (fn: float -> float) start epsilon =
    let rec step guess delta f0 factor =
        if delta > epsilon && guess <> guess - delta then
            let lower = fn (guess - delta)
            if lower < f0 then
                step (guess - delta) (delta * factor) lower factor
            else
                let upper = fn (guess + delta)
                if upper < f0 then
                    step (guess + delta) (delta * factor) upper factor
                else
                    step guess (delta * 0.5) f0 0.5
        else
            guess
    step start (if start <> 0.0 then start else 1.0) (fn start) 2.0

// the variance of the residuals, f r / (length - 1), divided by the sum of the squared slopes d guess / d r
let covariance r =
    let slope i =
        let eri = exp (r * float i)
        let denom = 1.0 + n0 * (eri - 1.0) / K
        n0 * float i * eri * (1.0 - n0 / K) / (denom * denom)
    let slopes = Seq.init actual.Length slope |> Seq.sumBy (fun s -> s * s)
    f r / float (actual.Length - 1) / slopes

let r = solve f 0.5 0.0
let R0 = exp (12.0 * r)
// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the
// decimal point; the "e3" format writes three exponent digits (e-008), so a custom format asks for two.
let inv = CultureInfo.InvariantCulture
Console.WriteLine(String.Format(inv, "The r for the world Covid-19 data is: [{0:F8}] , with covariance of [[{1:0.000e+00}]]", r, covariance r))
Console.WriteLine(String.Format(inv, "The calculated R0 is then [{0:F7}]", R0))
