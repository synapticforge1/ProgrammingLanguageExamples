// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)
for s in [ "http%3A%2F%2Ffoo%20bar%2F"; "google.com/search?q=%60Abdu%27l-Bah%C3%A1"; "%25%32%35" ] do
    printfn "%s" (Uri.UnescapeDataString s)
