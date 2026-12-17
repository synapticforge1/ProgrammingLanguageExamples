// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
open System
open System.Text

let loc =
    [ "LC_ALL"; "LC_CTYPE"; "LANG" ]
    |> List.map Environment.GetEnvironmentVariable
    |> List.tryFind (fun v -> not (String.IsNullOrEmpty v))
    |> Option.defaultValue ""

if not (loc.ToUpperInvariant().Contains "UTF") then
    eprintfn "Unicode support is not announced by the locale."

let bytes = UTF8Encoding(false).GetBytes "\u25b3\n"
use stdout' = Console.OpenStandardOutput()
stdout'.Write(bytes, 0, bytes.Length)
stdout'.Flush()
