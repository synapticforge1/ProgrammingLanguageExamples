// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

// Octets of the quantity, most significant group first, continuation flag on all but the last.
let toVlqCollection (integer: uint64) : byte list =
    let rec groups n acc =
        let acc' = byte (n &&& 0x7fUL) :: acc
        if n > 0x7fUL then groups (n >>> 7) acc' else acc'
    match groups integer [] with
    | [] -> []
    | l -> (l |> List.take (l.Length - 1) |> List.map (fun b -> b ||| 0x80uy)) @ [ List.last l ]

let fromVlqCollection (vlq: byte list) : uint64 =
    let mutable integer = 0UL
    let mutable fin = false
    for b in vlq do
        if not fin then
            integer <- (integer <<< 7) ||| (uint64 b &&& 0x7fUL)
            if b &&& 0x80uy = 0uy then fin <- true
    integer

// Printing for the shared output: octets as groups of eight bits joined by '_'.
let octetBits (b: int) = Convert.ToString(b &&& 0xFF, 2).PadLeft(8, '0')

let binString (n: uint64) =
    let mutable count = 1
    while count < 8 && (n >>> (8 * count)) <> 0UL do count <- count + 1
    [ for i in count - 1 .. -1 .. 0 -> octetBits (int ((n >>> (8 * i)) &&& 0xFFUL)) ] |> String.concat "_"

// Most significant group first, continuation flag set on all but the first octet.
let vlqString (seq: byte list) =
    seq |> List.mapi (fun i b -> octetBits ((int b &&& 0x7F) ||| (if i > 0 then 0x80 else 0))) |> String.concat "_"

for n in [ 254UL; 255UL; 256UL; 257UL; 65534UL; 65535UL; 65536UL; 65537UL; 0x200000UL; 0x1fffffUL ] do
    let seq = toVlqCollection n
    printfn "int: %7d bin: %26s vlq: %35s vlq->int: %7d" n (binString n) (vlqString seq) (fromVlqCollection seq)
