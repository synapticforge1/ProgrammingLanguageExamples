// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let m2fEncode (s: string) =
    let mutable st = List.ofSeq "abcdefghijklmnopqrstuvwxyz"
    [ for ch in s do
        let i = List.findIndex ((=) ch) st
        st <- ch :: (st |> List.removeAt i)
        yield i ]

let m2fDecode (sq: int list) =
    let mutable st = List.ofSeq "abcdefghijklmnopqrstuvwxyz"
    let chars =
        [ for i in sq do
            let ch = st.[i]
            st <- ch :: (st |> List.removeAt i)
            yield ch ]
    System.String(Array.ofList chars)

for s in [ "broood"; "bananaaa"; "hiphophiphop" ] do
    let encode = m2fEncode s
    let decode = m2fDecode encode
    printfn "%14s encodes to [%s], decodes back to '%s'" ("'" + s + "'") (encode |> List.map string |> String.concat ", ") decode
    if decode <> s then failwith "Whoops!"
