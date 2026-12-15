// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let wrap (text: string) (lineWidth: int) =
    let words = text.Split(' ')
    let sb = System.Text.StringBuilder(words.[0])
    let mutable spaceLeft = lineWidth - words.[0].Length
    for word in Array.skip 1 words do
        if word.Length + 1 > spaceLeft then
            sb.Append("\n").Append(word) |> ignore
            spaceLeft <- lineWidth - word.Length
        else
            sb.Append(" ").Append(word) |> ignore
            spaceLeft <- spaceLeft - (1 + word.Length)
    sb.ToString()

let txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour."

printfn "%s" (wrap txt 75)
printfn ""
printfn "%s" (wrap txt 45)
printfn ""
printfn "%s" (wrap txt 85)
