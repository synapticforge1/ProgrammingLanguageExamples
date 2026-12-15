// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data (one string, both results). See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let stripControl (arg:string) =
    String(Array.filter (fun x -> not (Char.IsControl(x))) (arg.ToCharArray()))
//end stripControl

let stripExtended (arg:string) =
    let numArr = Array.map (fun (x:char) -> Convert.ToUInt16(x)) (arg.ToCharArray()) in
    String([|for num in numArr do if num >= 32us && num <= 126us then yield Convert.ToChar(num) |])
//end stripExtended

let test = "\ba\u0000b\n\rc\fdÃ"
printfn "%s" (stripControl test)
printfn "%s" (stripExtended test)
