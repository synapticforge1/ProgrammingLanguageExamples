// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One bit per pin in a uint16 flags enum, like the Go version; the struct shows nine bool fields.
open System

[<Flags>]
type Rs232P9 =
    | CD = 1us
    | RD = 2us
    | TD = 4us
    | DTR = 8us
    | SG = 16us
    | DSR = 32us
    | RTS = 64us
    | CTS = 128us
    | RI = 256us

[<Struct>]
type Rs232Bools =
    val mutable cd: bool
    val mutable rd: bool
    val mutable td: bool
    val mutable dtr: bool
    val mutable sg: bool
    val mutable dsr: bool
    val mutable rts: bool
    val mutable cts: bool
    val mutable ri: bool

let p = Rs232P9.RI ||| Rs232P9.TD ||| Rs232P9.CD
let word = uint16 p
printfn "RS-232 9-pin plug as an F# [<Flags>] enum over uint16"
printfn "size: %d bytes" sizeof<Rs232P9>
printfn "size as nine bool fields: %d bytes" sizeof<Rs232Bools>
printfn "word: 0x%04x" word
let names = [ "CD"; "RD"; "TD"; "DTR"; "SG"; "DSR"; "RTS"; "CTS"; "RI" ]
names
|> List.mapi (fun i n -> sprintf "%s=%d" n ((int word >>> i) &&& 1))
|> String.concat " "
|> printfn "%s"
