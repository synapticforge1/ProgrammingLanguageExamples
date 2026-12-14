// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let lAlphabet = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
let rAlphabet = "PTLNBQDEOYSFAVZKGJRIHWXUMC"

let show (left: char[]) (right: char[]) =
    printfn "%s %s" (System.String(left)) (System.String(right))

// encrypt true: look up in the right wheel, read the left; false is the reverse.
let exec (text: string) (encrypt: bool) (showSteps: bool) : string =
    let left = lAlphabet.ToCharArray()
    let right = rAlphabet.ToCharArray()
    let eText = Array.zeroCreate<char> text.Length
    let temp = Array.zeroCreate<char> 26
    if showSteps then
        printfn "======================================================"
        printfn "          left:                     right: "
        printfn "======================================================"
        show left right
        printfn ""
    for i in 0 .. text.Length - 1 do
        let index =
            if encrypt then
                let ix = System.Array.IndexOf(right, text.[i])
                eText.[i] <- left.[ix]
                ix
            else
                let ix = System.Array.IndexOf(left, text.[i])
                eText.[i] <- right.[ix]
                ix

        // permute left
        for j in index .. 25 do temp.[j - index] <- left.[j]
        for j in 0 .. index - 1 do temp.[26 - index + j] <- left.[j]
        let mutable store = temp.[1]
        for j in 2 .. 13 do temp.[j - 1] <- temp.[j]
        temp.[13] <- store
        temp.CopyTo(left, 0)

        // permute right
        for j in index .. 25 do temp.[j - index] <- right.[j]
        for j in 0 .. index - 1 do temp.[26 - index + j] <- right.[j]
        store <- temp.[0]
        for j in 1 .. 25 do temp.[j - 1] <- temp.[j]
        temp.[25] <- store
        store <- temp.[2]
        for j in 3 .. 13 do temp.[j - 1] <- temp.[j]
        temp.[13] <- store
        temp.CopyTo(right, 0)

        if showSteps then show left right
    System.String(eText)

let plainText = "WELLDONEISBETTERTHANWELLSAID"
printfn "L: %s" lAlphabet
printfn "R: %s" rAlphabet
printfn "I: %s" plainText
let cipherText = exec plainText true false
printfn "O: %s\n" cipherText
exec plainText true true |> ignore
let plainText2 = exec cipherText false false
printfn "\nD: %s" plainText2
