// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let getCode (c: char) =
    match c with
    | 'B' | 'F' | 'P' | 'V' -> "1"
    | 'C' | 'G' | 'J' | 'K' | 'Q' | 'S' | 'X' | 'Z' -> "2"
    | 'D' | 'T' -> "3"
    | 'L' -> "4"
    | 'M' | 'N' -> "5"
    | 'R' -> "6"
    | 'H' | 'W' -> "-"
    | _ -> ""

let soundex (s: string) =
    if s = "" then ""
    else
        let s = s.ToUpper()
        let sb = System.Text.StringBuilder()
        sb.Append(s.[0]) |> ignore
        let mutable prev = getCode s.[0]
        let mutable count = 1
        for i in 1 .. s.Length - 1 do
            if count < 4 then
                let curr = getCode s.[i]
                if curr <> "" && curr <> "-" && curr <> prev then
                    sb.Append(curr) |> ignore
                    count <- count + 1
                if curr <> "-" then prev <- curr
        sb.ToString().PadRight(4, '0').Substring(0, 4)

let pairs =
    [ "Ashcraft", "A261"; "Ashcroft", "A261"; "Gauss", "G200"; "Ghosh", "G200"
      "Hilbert", "H416"; "Heilbronn", "H416"; "Lee", "L000"; "Lloyd", "L300"
      "Moses", "M220"; "Pfister", "P236"; "Robert", "R163"; "Rupert", "R163"
      "Rubin", "R150"; "Tymczak", "T522"; "Soundex", "S532"; "Example", "E251" ]

for (name, code) in pairs do
    printfn "%s -> %s -> %s" (name.PadRight 9) code ((soundex name = code).ToString().ToLower())
