// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

let FETCH, STORE, PUSH, ADD = 0, 1, 2, 3
let JMP, JZ, PRTC, PRTS, PRTI, HALT = 18, 19, 20, 21, 22, 23

let nodeNames =
    [| "Identifier"; "String"; "Integer"; "Sequence"; "If"; "Prtc"; "Prts"; "Prti"; "While"; "Assign"
       "Negate"; "Not"; "Multiply"; "Divide"; "Mod"; "Add"; "Subtract"; "Less"; "LessEqual"; "Greater"
       "GreaterEqual"; "Equal"; "NotEqual"; "And"; "Or" |]

// opcode of each operator node
let operators =
    dict [ "Less", 8; "Greater", 9; "LessEqual", 10; "GreaterEqual", 11; "Equal", 12; "NotEqual", 13
           "And", 14; "Or", 15; "Subtract", 4; "Add", 3; "Divide", 6; "Multiply", 5; "Mod", 7
           "Negate", 16; "Not", 17 ]

let opNames =
    [| "fetch"; "store"; "push"; "add"; "sub"; "mul"; "div"; "mod"; "lt"; "gt"; "le"; "ge"; "eq"; "ne"
       "and"; "or"; "neg"; "not"; "jmp"; "jz"; "prtc"; "prts"; "prti"; "halt" |]

type Node =
    { Type: string
      Left: Node option
      Right: Node option
      Value: string }

let code = ResizeArray<int>()
let stringPool = ResizeArray<string>()
let globals = ResizeArray<string>()

let fail (msg: string) : 'a =
    printfn "%s" msg
    exit 1

let emitWord (x: int) =
    for i in 0 .. 3 do
        code.Add((x >>> (8 * i)) &&& 0xff)

let emitWordAt (at: int) (n: int) =
    for i in 0 .. 3 do
        code.[at + i] <- (n >>> (8 * i)) &&& 0xff

let bytesToInt (at: int) : int =
    let mutable v = 0u
    for i in 0 .. 3 do
        v <- v ||| (uint32 code.[at + i] <<< (8 * i))
    int v

let hole () =
    let t = code.Count
    emitWord 0
    t

let fetchOffset (items: ResizeArray<string>) (name: string) =
    let n = items.IndexOf name
    if n >= 0 then n
    else
        items.Add name
        items.Count - 1

let rec codeGen (x: Node option) =
    match x with
    | None -> ()
    | Some x ->
        match x.Type with
        | "Identifier" ->
            code.Add FETCH
            emitWord (fetchOffset globals x.Value)
        | "Integer" ->
            code.Add PUSH
            emitWord (int x.Value)
        | "String" ->
            code.Add PUSH
            emitWord (fetchOffset stringPool x.Value)
        | "Assign" ->
            let n = fetchOffset globals x.Left.Value.Value
            codeGen x.Right
            code.Add STORE
            emitWord n
        | "If" ->
            codeGen x.Left                  // expr
            code.Add JZ                     // if false, jump
            let p1 = hole ()                // make room for jump dest
            let body = x.Right.Value
            codeGen body.Left               // if true statements
            let mutable p2 = 0
            if body.Right.IsSome then
                code.Add JMP                // jump over else statements
                p2 <- hole ()
            emitWordAt p1 (code.Count - p1)
            if body.Right.IsSome then
                codeGen body.Right          // else statements
                emitWordAt p2 (code.Count - p2)
        | "While" ->
            let p1 = code.Count
            codeGen x.Left
            code.Add JZ
            let p2 = hole ()
            codeGen x.Right
            code.Add JMP                    // jump back to the top
            emitWord (p1 - code.Count)
            emitWordAt p2 (code.Count - p2)
        | "Sequence" ->
            codeGen x.Left
            codeGen x.Right
        | "Prtc" ->
            codeGen x.Left
            code.Add PRTC
        | "Prti" ->
            codeGen x.Left
            code.Add PRTI
        | "Prts" ->
            codeGen x.Left
            code.Add PRTS
        | "Negate" | "Not" ->
            codeGen x.Left
            code.Add operators.[x.Type]
        | t when operators.ContainsKey t ->
            codeGen x.Left
            codeGen x.Right
            code.Add operators.[t]
        | t -> fail (sprintf "error in code generator - found %s, expecting operator" t)

let listCode () =
    let sb = StringBuilder()
    sb.Append(sprintf "Datasize: %d Strings: %d\n" globals.Count stringPool.Count) |> ignore
    for s in stringPool do
        sb.Append(s).Append('\n') |> ignore
    let mutable pc = 0
    while pc < code.Count do
        sb.Append(sprintf "%4d " pc) |> ignore
        let op = code.[pc]
        pc <- pc + 1
        if op = FETCH || op = STORE then
            sb.Append(sprintf "%s [%d]\n" opNames.[op] (bytesToInt pc)) |> ignore
            pc <- pc + 4
        elif op = PUSH then
            sb.Append(sprintf "push  %d\n" (bytesToInt pc)) |> ignore
            pc <- pc + 4
        elif op = JMP then
            sb.Append(sprintf "jmp    (%d) %d\n" (bytesToInt pc) (pc + bytesToInt pc)) |> ignore
            pc <- pc + 4
        elif op = JZ then
            sb.Append(sprintf "jz     (%d) %d\n" (bytesToInt pc) (pc + bytesToInt pc)) |> ignore
            pc <- pc + 4
        elif op >= ADD && op <= HALT then
            sb.Append(opNames.[op]).Append('\n') |> ignore
        else
            fail (sprintf "list_code: Unknown opcode %d" op)
    Console.Out.Write(sb.ToString())

let fileName =
    let a = fsi.CommandLineArgs
    if a.Length > 1 then a.[1] else "rsc/input.txt"

if not (File.Exists fileName) then fail ("Can't open " + fileName)
let inputLines = File.ReadAllLines fileName
let mutable inputPos = 0

let rec loadAst () : Node option =
    let line =
        if inputPos < inputLines.Length then
            inputPos <- inputPos + 1
            inputLines.[inputPos - 1].TrimEnd()
        else ""
    let sp = line.IndexOf ' '
    let text = if sp < 0 then line else line.Substring(0, sp)
    if text = ";" then None
    else
        if not (Array.contains text nodeNames) then fail ("Unknown token " + text)
        if sp >= 0 then
            Some { Type = text; Left = None; Right = None; Value = line.Substring(sp).TrimStart() }
        else
            let left = loadAst ()
            let right = loadAst ()
            Some { Type = text; Left = left; Right = right; Value = "" }

let tree = loadAst ()
codeGen tree
code.Add HALT
listCode ()
