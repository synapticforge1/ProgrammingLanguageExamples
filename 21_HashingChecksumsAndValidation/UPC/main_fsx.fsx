// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let leftDigits =
    [| "   ## #"; "  ##  #"; "  #  ##"; " #### #"; " #   ##"
       " ##   #"; " # ####"; " ### ##"; " ## ###"; "   # ##" |]

// right-hand digits are the left-hand ones with spaces and hashes swapped
let rightDigits =
    leftDigits |> Array.map (fun s -> String.map (fun c -> if c = ' ' then '#' else ' ') s)

let endSentinel = "# #"
let midSentinel = " # # "

let part (s: string) pos len =
    if pos + len <= s.Length then s.Substring(pos, len) else ""

let decode (candidate: string) : bool * int list =
    let output = ResizeArray<int>()
    let mutable pos = 0
    let mutable ok = part candidate pos endSentinel.Length = endSentinel
    if ok then pos <- pos + endSentinel.Length

    let readDigits (table: string[]) =
        let mutable i = 0
        while ok && i < 6 do
            let d = System.Array.IndexOf(table, part candidate pos 7)
            if d < 0 then ok <- false
            else
                output.Add d
                pos <- pos + 7
            i <- i + 1

    if ok then readDigits leftDigits
    if ok then
        if part candidate pos midSentinel.Length = midSentinel then pos <- pos + midSentinel.Length
        else ok <- false
    if ok then readDigits rightDigits
    if ok && part candidate pos endSentinel.Length <> endSentinel then ok <- false

    if not ok then (false, List.ofSeq output)
    else
        let sum = output |> Seq.mapi (fun i v -> if i % 2 = 0 then v * 3 else v) |> Seq.sum
        (sum % 10 = 0, List.ofSeq output)

let showList (l: int list) = "[" + String.concat ", " (List.map string l) + "]"

let decodeUpc (input: string) =
    let candidate = input.Trim()
    let (valid, result) = decode candidate
    if valid then printfn "%s" (showList result)
    else
        let reversed = System.String(Array.rev (candidate.ToCharArray()))
        let (validRev, resultRev) = decode reversed
        if validRev then printfn "%s Upside down" (showList resultRev)
        elif resultRev.Length = 12 then printfn "Invalid checksum"
        else printfn "Invalid digit(s)"

let barcodes =
    [
        "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       "
        "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         "
        "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         "
        "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        "
        "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          "
        "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         "
        "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        "
        "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         "
        "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       "
        "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         "
    ]

barcodes |> List.iter decodeUpc
