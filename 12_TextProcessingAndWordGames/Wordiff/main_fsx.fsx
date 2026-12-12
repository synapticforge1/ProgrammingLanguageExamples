// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Collections.Generic

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
let startWord = "boat"
let scriptedInput = [| "alice bob"; "coat"; "cat"; "cart"; "dart"; "dirt"; "dirty"; "dusty" |]
let mutable scriptPos = 0

// readLine stands in for reading a line: print the prompt and the next scripted line.
let readLine (prompt: string) =
    let line = scriptedInput.[scriptPos]
    scriptPos <- scriptPos + 1
    printfn "%s%s" prompt line
    line

let validWord (w: string) = w.Length >= 3 && w |> Seq.forall (fun c -> c >= 'a' && c <= 'z')

let loadDictionary (fname: string) =
    let dic = HashSet<string>()
    if File.Exists fname then
        for line in File.ReadLines fname do
            let w = line.Trim().ToLowerInvariant()
            if validWord w then dic.Add w |> ignore
    else
        printfn "File not found: %s" fname
    dic

let capitalize (s: string) =
    if s = "" then s else s.Substring(0, 1).ToUpperInvariant() + s.Substring(1).ToLowerInvariant()

let getPlayers () =
    let names = (readLine "Space separated list of contestants (leave empty for single player): ").Trim()
    if names = "" then [| "User" |]
    else names.Split([| ' ' |], StringSplitOptions.RemoveEmptyEntries) |> Array.map capitalize

let isWordiffRemoval (word: string) (prev: string) comment =
    let ans = seq { 0 .. prev.Length - 1 } |> Seq.exists (fun i -> prev.Remove(i, 1) = word)
    if not ans && comment then printfn "Word is not derived by removal of one letter."
    ans

let isWordiffInsertion (word: string) (prev: string) comment =
    let diff = Array.zeroCreate<int> 26
    for c in word do diff.[int c - int 'a'] <- diff.[int c - int 'a'] + 1
    for c in prev do diff.[int c - int 'a'] <- diff.[int c - int 'a'] - 1
    let extra = diff |> Array.sumBy (fun d -> if d > 0 then d else 0)
    if extra <> 1 then
        if comment then printfn "More than one character insertion difference."
        false
    else
        let ans = seq { 0 .. word.Length - 1 } |> Seq.exists (fun i -> word.Remove(i, 1) = prev)
        if not ans && comment then printfn "Word is not derived by insertion of one letter."
        ans

let isWordiffChange (word: string) (prev: string) comment =
    let mutable diffcount = 0
    for i in 0 .. word.Length - 1 do
        if word.[i] <> prev.[i] then diffcount <- diffcount + 1
    if diffcount <> 1 then
        if comment then printfn "More or less than exactly one character changed."
        false
    else
        true

let isWordiff (wordiffs: List<string>) (word: string) (dic: HashSet<string>) comment =
    if not (dic.Contains word) then
        if comment then printfn "That word is not in my dictionary"
        false
    elif wordiffs.Contains word then
        if comment then printfn "That word was already used."
        false
    else
        let prev = wordiffs.[wordiffs.Count - 1]
        if word.Length < prev.Length then isWordiffRemoval word prev comment
        elif word.Length > prev.Length then isWordiffInsertion word prev comment
        else isWordiffChange word prev comment

// couldHaveGot returns valid alternative words in alphabetical order, at most limit of them.
let couldHaveGot (wordiffs: List<string>) (dic: HashSet<string>) limit =
    dic
    |> Seq.filter (fun w -> not (wordiffs.Contains w) && isWordiff wordiffs w dic false)
    |> Seq.sortWith (fun a b -> String.CompareOrdinal(a, b))
    |> Seq.truncate limit
    |> Seq.toList

printfn "--- WELCOME TO WORDIFF ---"
printfn "HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter."
printfn "Example: CAT -> COAT -> BOAT -> BOT"
printfn "%s" (String('-', 26))

printfn "Initializing dictionary..."
let dic = loadDictionary "rsc/words.txt"
if dic.Count = 0 then
    printfn "Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists."
else
    // The start word must be three or four letters long
    if not (dic.Contains startWord) || (startWord.Length <> 3 && startWord.Length <> 4) then
        failwith "bad start word"
    let wordiffs = List<string>([ startWord ])

    let players = getPlayers ()
    printfn "\nStarting word: %s" startWord

    let mutable turn = 0
    let mutable playing = true
    while playing do
        let name = players.[turn % players.Length]
        let word = (readLine (sprintf "%s (%s): " name wordiffs.[wordiffs.Count - 1])).Trim().ToLowerInvariant()
        if isWordiff wordiffs word dic true then
            wordiffs.Add word
            turn <- turn + 1
        else
            printfn "\nGAME OVER %s!" name
            let suggestions = couldHaveGot wordiffs dic 10
            if not suggestions.IsEmpty then
                printfn "You could have used: %s" (String.Join(", ", suggestions))
            playing <- false
