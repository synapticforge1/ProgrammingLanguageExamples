// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_ts.ts (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

/// Encodes a Unicode code point to UTF-8 bytes.
let utf8Encode (codePoint: int) : byte[] =
    Encoding.UTF8.GetBytes(Char.ConvertFromUtf32 codePoint)

/// Decodes UTF-8 bytes back to a Unicode code point.
let utf8Decode (bytes: byte[]) : int =
    Char.ConvertToUtf32(Encoding.UTF8.GetString bytes, 0)

// .NET has no Unicode character names, so the five names are listed here.
let unicodeNames =
    dict [ 0x0041, "LATIN CAPITAL LETTER A"
           0x00F6, "LATIN SMALL LETTER O WITH DIAERESIS"
           0x0416, "CYRILLIC CAPITAL LETTER ZHE"
           0x20AC, "EURO SIGN"
           0x1D11E, "MUSICAL SYMBOL G CLEF" ]

// write UTF-8 without a byte order mark, whatever the console code page is
let stdout' = Console.OpenStandardOutput()
let print (s: string) =
    let b = UTF8Encoding(false).GetBytes(s + "\n")
    stdout'.Write(b, 0, b.Length)

print "Char  Name                                 Unicode  UTF-8         Decoded"
for cp in [ 0x0041; 0x00F6; 0x0416; 0x20AC; 0x1D11E ] do
    let bytes = utf8Encode cp
    let hex = bytes |> Array.map (fun b -> b.ToString("X2")) |> String.concat " "
    let decoded = utf8Decode bytes
    let n = if cp <= 0xFFFF then 4 else 5
    let m = if decoded <= 0xFFFF then 12 else 11
    print (Char.ConvertFromUtf32 cp + String(' ', n - 1) + "  " + unicodeNames.[cp].PadRight 35
           + "  U+" + cp.ToString("X5") + "  " + hex.PadRight m + "  " + Char.ConvertFromUtf32 decoded)
