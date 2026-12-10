// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let toks (s: string) : string[] =
    if s.Contains ' ' then s.Split([| ' ' |], System.StringSplitOptions.RemoveEmptyEntries)
    else s.ToCharArray() |> Array.map string

let orderDisjoint (data: string[]) (items: string[]) =
    let used = Array.zeroCreate<bool> data.Length
    let idx = ResizeArray<int>()
    for it in items do
        let mutable j = 0
        let mutable found = false
        while not found && j < data.Length do
            if not used.[j] && data.[j] = it then
                used.[j] <- true
                idx.Add j
                found <- true
            j <- j + 1
    idx.Sort()
    for i in 0 .. idx.Count - 1 do
        data.[idx.[i]] <- items.[i]

let cases =
    [ "the cat sat on the mat", "mat cat"; "the cat sat on the mat", "cat mat"
      "ABCABCABC", "CACA"; "ABCABDABE", "EADA"; "AB", "B"; "AB", "BA"; "ABBA", "BA"
      "", ""; "A", "A"; "AB", ""; "ABBA", "AB"; "ABAB", "AB"; "ABAB", "BABA"
      "ABCCBA", "ACAC"; "ABCCBA", "CACA" ]

for (ds, iss) in cases do
    let d = toks ds
    let it = toks iss
    let a = ("'" + String.concat " " d + "'").PadRight 24
    let b = ("'" + String.concat " " it + "'").PadRight 9
    orderDisjoint d it
    printfn "Data M: %s Order N: %s -> M' '%s'" a b (String.concat " " d)
