// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.Numerics

let rec fft (x: Complex[]) : Complex[] =
    let N = x.Length
    if N <= 1 then x
    else
        let even = fft [| for i in 0 .. 2 .. N - 1 -> x.[i] |]
        let odd = fft [| for i in 1 .. 2 .. N - 1 -> x.[i] |]
        let T = [| for k in 0 .. N / 2 - 1 -> Complex.Exp(Complex(0.0, -2.0 * Math.PI * float k / float N)) * odd.[k] |]
        Array.append (Array.map2 (fun (e: Complex) t -> e + t) even T) (Array.map2 (fun (e: Complex) t -> e - t) even T)

let x = [| 1.0; 1.0; 1.0; 1.0; 0.0; 0.0; 0.0; 0.0 |] |> Array.map (fun v -> Complex(v, 0.0))
printfn "%s" (String.Join(" ", fft x |> Array.map (fun f -> Complex.Abs(f).ToString("F3", CultureInfo.InvariantCulture))))
