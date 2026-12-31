// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
// A float or int base uses Math.Pow; a Decimal base fails on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
open System

let decimalPow (b: float) (e: int) : string =
    if b = 0.0 && e = 0 then failwith "InvalidOperation"
    "0"

let label = [| "0"; "0.0"; "0"; "0"; "-0.0"; "-0.0" |]
let isDecimal = [| false; false; true; false; false; true |]
let value = [| 0.0; 0.0; 0.0; 0.0; -0.0; -0.0 |]
let sb = Text.StringBuilder()
for i in 0 .. 5 do
    for j in 0 .. 5 do
        let ans =
            try
                if isDecimal.[i] then decimalPow value.[i] (int value.[j])
                else (Math.Pow(value.[i], value.[j])).ToString("F1", Globalization.CultureInfo.InvariantCulture)
            with _ -> "<Exception raised>"
        sb.Append(sprintf "%5s ** %-5s =   %s\n" label.[i] label.[j] ans) |> ignore
Console.Out.Write(sb.ToString())
