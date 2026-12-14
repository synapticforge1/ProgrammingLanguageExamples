// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
type HuffmanTree =
    | Leaf of freq: int * value: char
    | Node of freq: int * key: char * left: HuffmanTree * right: HuffmanTree  // key: first symbol, the tie-break

let freq t = match t with Leaf (f, _) -> f | Node (f, _, _, _) -> f
let key t = match t with Leaf (_, c) -> c | Node (_, k, _, _) -> k

// two trees with least frequency, then the lowest first symbol
let rec buildTree (trees: HuffmanTree list) =
    match List.sortBy (fun t -> (freq t, key t)) trees with
    | [ only ] -> only
    | a :: b :: rest -> buildTree (Node (freq a + freq b, key a, a, b) :: rest)
    | [] -> failwith "must contain at least one character"

let rec collectCodes (prefix: string) tree =
    match tree with
    | Leaf (f, c) -> [ (c, f, prefix) ]
    | Node (_, _, l, r) -> collectCodes (prefix + "0") l @ collectCodes (prefix + "1") r

let test = "this is an example for huffman encoding"

let symFreqs = test |> Seq.countBy id |> Seq.toList
let tree = symFreqs |> List.map (fun (c, f) -> Leaf (f, c)) |> buildTree

printfn "Symbol\tWeight\tHuffman Code"
for (c, f, code) in collectCodes "" tree |> List.sortBy (fun (c, _, code) -> (code.Length, c)) do
    printfn "%c\t\t%d\t\t%s" c f code
