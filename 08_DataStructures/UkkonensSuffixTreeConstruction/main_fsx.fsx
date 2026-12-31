// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Diagnostics
open System.IO
open System.Text

let leaf = -2 // an end of leaf means "the current leafEnd"

let mutable maxChar = 128
let mutable text = ""
let mutable size = 0

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
let mutable startA : int[] = [||]
let mutable endA : int[] = [||]
let mutable linkA : int[] = [||]
let mutable sidxA : int[] = [||]
let mutable child : int[] = [||]
let mutable nodeCount = 0

let mutable root = 0
let mutable lastNewNode = -1
let mutable activeNode = 0
let mutable activeEdge = -1
let mutable activeLength = 0
let mutable remainingSuffixCount = 0
let mutable leafEnd = -1

let newNode (start: int) (``end``: int) : int =
    let n = nodeCount
    nodeCount <- nodeCount + 1
    startA.[n] <- start
    endA.[n] <- ``end``
    linkA.[n] <- root
    sidxA.[n] <- -1
    n

let edgeLength (n: int) : int =
    if n = root then 0
    else (if endA.[n] = leaf then leafEnd else endA.[n]) - startA.[n] + 1

let walkDown (curr: int) : bool =
    let len = edgeLength curr
    if activeLength >= len then
        activeEdge <- activeEdge + len
        activeLength <- activeLength - len
        activeNode <- curr
        true
    else
        false

let extendSuffixTree (pos: int) =
    let c = int text.[pos]
    leafEnd <- pos
    remainingSuffixCount <- remainingSuffixCount + 1
    lastNewNode <- -1
    let mutable fin = false
    while not fin && remainingSuffixCount > 0 do
        if activeLength = 0 then activeEdge <- pos
        let idx = activeNode * maxChar + int text.[activeEdge]
        let mutable advance = true
        if child.[idx] = 0 then
            child.[idx] <- newNode pos leaf
            if lastNewNode <> -1 then
                linkA.[lastNewNode] <- activeNode
                lastNewNode <- -1
        else
            let next = child.[idx]
            if walkDown next then
                advance <- false
            elif int text.[startA.[next] + activeLength] = c then
                if lastNewNode <> -1 && activeNode <> root then
                    linkA.[lastNewNode] <- activeNode
                    lastNewNode <- -1
                activeLength <- activeLength + 1
                advance <- false
                fin <- true
            else
                let split = newNode startA.[next] (startA.[next] + activeLength - 1)
                child.[activeNode * maxChar + int text.[activeEdge]] <- split
                child.[split * maxChar + c] <- newNode pos leaf
                startA.[next] <- startA.[next] + activeLength
                child.[split * maxChar + int text.[startA.[next]]] <- next
                if lastNewNode <> -1 then linkA.[lastNewNode] <- split
                lastNewNode <- split
        if advance then
            remainingSuffixCount <- remainingSuffixCount - 1
            if activeNode = root && activeLength > 0 then
                activeLength <- activeLength - 1
                activeEdge <- pos - remainingSuffixCount + 1
            elif activeNode <> root then
                activeNode <- linkA.[activeNode]

let rec setSuffixIndexByDFS (n: int) (labelHeight: int) =
    let mutable isLeaf = true
    for i in 0 .. maxChar - 1 do
        let c = child.[n * maxChar + i]
        if c <> 0 then
            isLeaf <- false
            setSuffixIndexByDFS c (labelHeight + edgeLength c)
    if isLeaf then sidxA.[n] <- size - labelHeight

let buildSuffixTree (s: string) (alphabet: int) =
    text <- s
    maxChar <- alphabet
    size <- s.Length
    let maxNodes = 2 * size + 2
    startA <- Array.zeroCreate maxNodes
    endA <- Array.zeroCreate maxNodes
    linkA <- Array.zeroCreate maxNodes
    sidxA <- Array.zeroCreate maxNodes
    child <- Array.zeroCreate (maxNodes * maxChar)
    nodeCount <- 0
    root <- 0
    root <- newNode -1 -1
    activeNode <- root
    activeEdge <- -1
    activeLength <- 0
    remainingSuffixCount <- 0
    leafEnd <- -1
    for i in 0 .. size - 1 do
        extendSuffixTree i
    setSuffixIndexByDFS root 0

let mutable maxHeight = 0
let mutable substringStartIndex = 0

let rec doTraversal (n: int) (labelHeight: int) =
    if sidxA.[n] = -1 then
        for i in 0 .. maxChar - 1 do
            let c = child.[n * maxChar + i]
            if c <> 0 then doTraversal c (labelHeight + edgeLength c)
    elif sidxA.[n] > -1 && maxHeight < labelHeight - edgeLength n then
        maxHeight <- labelHeight - edgeLength n
        substringStartIndex <- sidxA.[n]

let getLongestRepeatedSubstring (label: string) =
    maxHeight <- 0
    substringStartIndex <- 0
    doTraversal root 0
    let b = StringBuilder(sprintf "  %s is: " (if label.Length = 0 then text else label))
    if maxHeight = 0 then b.Append("No repeated substring") |> ignore
    else b.Append(text, substringStartIndex, maxHeight) |> ignore
    printfn "%s" (b.ToString())

printfn "Longest Repeated Substring in:\n"
for t in [ "GEEKSFORGEEKS$"; "AAAAAAAAAA$"; "ABCDEFG$"; "ABABABA$"; "ATCGATCGA$"; "banana$"; "abcpqrabpqpq$"; "pqrpqpqabab$" ] do
    buildSuffixTree t 128
    getLongestRepeatedSubstring ""
printfn ""

let piStr = File.ReadAllText("rsc/piDigits.txt").Trim()
for number in [ 1000; 10000; 100000 ] do
    let sw = Stopwatch.StartNew()
    buildSuffixTree (piStr.Substring(0, number) + "$") 58
    getLongestRepeatedSubstring (sprintf "first %d d.p. of Pi" number)
    eprintfn "  (this took %dms)" sw.ElapsedMilliseconds
printfn "\nTimings are written to stderr."
