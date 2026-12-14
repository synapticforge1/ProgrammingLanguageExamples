// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Transliterated from main_cs.cs (Rosetta Code has no F# solution); decoding comes from System.Convert. Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

let data = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g="
let decoded = Encoding.UTF8.GetString(Convert.FromBase64String(data))
printfn "%s" decoded
