// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

let encode (s: string) =
    let sb = StringBuilder()
    for c in Encoding.UTF8.GetBytes s do
        let alnum = (c >= 48uy && c <= 57uy) || (c >= 65uy && c <= 90uy) || (c >= 97uy && c <= 122uy)
        if alnum then
            sb.Append(char c) |> ignore
        else
            sb.Append('%').Append(c.ToString("X2")) |> ignore
    sb.ToString()

printfn "%s" (encode "http://foo bar/")
printfn "%s" (encode "Hello, World! ~-._*'()+ é€")
