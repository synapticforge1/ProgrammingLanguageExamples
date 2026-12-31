// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let suffixes = [| ""; "K"; "M"; "G"; "T"; "P"; "E"; "Z"; "Y"; "X"; "W"; "V"; "U"; "googol" |]

let suffize (input: string) (digits: int option) (b: int) : string =
    let exponentDistance = if b = 2 then 10 else 3
    let num = input.Trim().Replace(",", "")
    let numSign = if num.[0] = '+' || num.[0] = '-' then num.Substring(0, 1) else ""
    let mutable value = abs (Double.Parse(num, CultureInfo.InvariantCulture))

    let mutable suffixIndex = 0
    if b = 10 && value >= 1e100 then
        suffixIndex <- 13
        value <- value / 1e100
    elif value > 1.0 then
        let magnitude = floor (log value / log (float b))
        suffixIndex <- min (int (floor (magnitude / float exponentDistance))) 12
        value <- value / Math.Pow(float b, float (exponentDistance * suffixIndex))

    let numStr =
        match digits with
        | Some d -> value.ToString("F" + string d, CultureInfo.InvariantCulture)
        | None -> value.ToString("F3", CultureInfo.InvariantCulture).TrimEnd('0').TrimEnd('.')
    numSign + numStr + suffixes.[suffixIndex] + (if b = 2 then "i" else "")

let tests : (string * int option * int option) list =
    [ ("87,654,321", None, None)
      ("-998,877,665,544,332,211,000", Some 3, None)
      ("+112,233", Some 0, None)
      ("16,777,216", Some 1, None)
      ("456,789,100,000,000", Some 2, None)
      ("456,789,100,000,000", Some 2, Some 10)
      ("456,789,100,000,000", Some 5, Some 2)
      ("456,789,100,000.000e+00", Some 0, Some 10)
      ("+16777216", None, Some 2)
      ("1.2e101", None, None) ]

for (num, digits, b) in tests do
    let mutable label = num
    if digits.IsSome || b.IsSome then
        label <- label + " " + (match digits with Some d -> string d | None -> "None")
    match b with
    | Some x -> label <- label + " " + string x
    | None -> ()
    printfn "%s : %s" label (suffize num digits (defaultArg b 10))
