// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let removeComments (line: string) (sep: string) =
    let mutable result = line
    for s in sep do
        let i = result.IndexOf(s)
        if i >= 0 then
            result <- result.Substring(0, i)
    result.Trim()

printfn "%s" (removeComments "apples ; pears # and bananas" ";#")
printfn "%s" (removeComments "apples ; pears # and bananas" "!")
