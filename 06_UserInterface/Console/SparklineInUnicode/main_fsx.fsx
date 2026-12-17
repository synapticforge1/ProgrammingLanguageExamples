// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.Text
open System.Text.RegularExpressions

Console.OutputEncoding <- UTF8Encoding(false)

let bar = "▁▂▃▄▅▆▇█"

let sparkline (numbers: float[]) =
    let mn, mx = Array.min numbers, Array.max numbers
    let extent = mx - mn
    let sp =
        numbers
        |> Array.map (fun n -> bar.[min (bar.Length - 1) (int ((n - mn) / extent * float bar.Length))])
        |> String
    mn, mx, sp

for line in [ "0 0 1 1"
              " 0 1 19 20"
              " 0 999 4000 4999 7000 7999"
              "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1"
              "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 " ] do
    Console.Write("\nNumbers: " + line + "\n")
    let numbers = Regex.Split(line.Trim(), @"[\s,]+") |> Array.map (fun s -> Double.Parse(s, CultureInfo.InvariantCulture))
    let mn, mx, sp = sparkline numbers
    Console.Write("  min: " + mn.ToString("F6", CultureInfo.InvariantCulture) + "; max: " + mx.ToString("F6", CultureInfo.InvariantCulture) + "\n")
    Console.Write("  " + sp + "\n")
