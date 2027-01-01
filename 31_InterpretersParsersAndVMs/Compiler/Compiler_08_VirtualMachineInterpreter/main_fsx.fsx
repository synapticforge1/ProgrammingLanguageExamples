// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
open System
open System.IO
open System.Text
open System.Collections.Generic

let FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD = 0, 1, 2, 3, 4, 5, 6, 7
let LT, GT, LE, GE, EQ, NE, AND, OR, NEG, NOT = 8, 9, 10, 11, 12, 13, 14, 15, 16, 17
let JMP, JZ, PRTC, PRTS, PRTI, HALT = 18, 19, 20, 21, 22, 23

let codeMap =
    dict [ "fetch", FETCH; "store", STORE; "push", PUSH; "add", ADD; "sub", SUB; "mul", MUL
           "div", DIV; "mod", MOD; "lt", LT; "gt", GT; "le", LE; "ge", GE; "eq", EQ; "ne", NE
           "and", AND; "or", OR; "not", NOT; "neg", NEG; "jmp", JMP; "jz", JZ
           "prtc", PRTC; "prts", PRTS; "prti", PRTI; "halt", HALT ]

let code = List<byte>()
let stringPool = List<string>()
let wordSize = 4
let out = StringBuilder()

let error (msg: string) : 'a =
    printfn "%s" msg
    exit 1

let emitWord (x: int) =
    for b in BitConverter.GetBytes x do code.Add b

let bytesToInt (pc: int) = BitConverter.ToInt32(code.GetRange(pc, 4).ToArray(), 0)

let pop (s: List<int>) =
    let v = s.[s.Count - 1]
    s.RemoveAt(s.Count - 1)
    v

let runVM (dataSize: int) =
    let stack = List<int>()
    for _ in 0 .. dataSize do stack.Add 0
    let mutable pc = 0
    let mutable running = true
    while running do
        let op = int code.[pc]
        pc <- pc + 1
        let n = stack.Count
        if op = FETCH then
            stack.Add(stack.[bytesToInt pc])
            pc <- pc + wordSize
        elif op = STORE then
            let v = pop stack
            stack.[bytesToInt pc] <- v
            pc <- pc + wordSize
        elif op = PUSH then
            stack.Add(bytesToInt pc)
            pc <- pc + wordSize
        elif op = ADD then stack.[n - 2] <- stack.[n - 2] + stack.[n - 1]; pop stack |> ignore
        elif op = SUB then stack.[n - 2] <- stack.[n - 2] - stack.[n - 1]; pop stack |> ignore
        elif op = MUL then stack.[n - 2] <- stack.[n - 2] * stack.[n - 1]; pop stack |> ignore
        // use C like division semantics
        elif op = DIV then stack.[n - 2] <- stack.[n - 2] / stack.[n - 1]; pop stack |> ignore
        elif op = MOD then stack.[n - 2] <- stack.[n - 2] % stack.[n - 1]; pop stack |> ignore
        elif op = LT then stack.[n - 2] <- (if stack.[n - 2] < stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = GT then stack.[n - 2] <- (if stack.[n - 2] > stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = LE then stack.[n - 2] <- (if stack.[n - 2] <= stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = GE then stack.[n - 2] <- (if stack.[n - 2] >= stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = EQ then stack.[n - 2] <- (if stack.[n - 2] = stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = NE then stack.[n - 2] <- (if stack.[n - 2] <> stack.[n - 1] then 1 else 0); pop stack |> ignore
        elif op = AND then stack.[n - 2] <- (if stack.[n - 2] <> 0 && stack.[n - 1] <> 0 then 1 else 0); pop stack |> ignore
        elif op = OR then stack.[n - 2] <- (if stack.[n - 2] <> 0 || stack.[n - 1] <> 0 then 1 else 0); pop stack |> ignore
        elif op = NEG then stack.[n - 1] <- -stack.[n - 1]
        elif op = NOT then stack.[n - 1] <- (if stack.[n - 1] = 0 then 1 else 0)
        elif op = JMP then pc <- pc + bytesToInt pc
        elif op = JZ then
            if pop stack <> 0 then pc <- pc + wordSize
            else pc <- pc + bytesToInt pc
        elif op = PRTC then out.Append(char (pop stack)) |> ignore
        elif op = PRTS then out.Append(stringPool.[pop stack]) |> ignore
        elif op = PRTI then out.Append(pop stack) |> ignore
        elif op = HALT then running <- false

let strTrans (srce: string) =
    let dest = StringBuilder()
    let mutable i = 0
    while i < srce.Length do
        if srce.[i] = '\\' && i + 1 < srce.Length then
            if srce.[i + 1] = 'n' then
                dest.Append('\n') |> ignore
                i <- i + 2
            elif srce.[i + 1] = '\\' then
                dest.Append('\\') |> ignore
                i <- i + 2
            else
                dest.Append(srce.[i]) |> ignore
                i <- i + 1
        else
            dest.Append(srce.[i]) |> ignore
            i <- i + 1
    dest.ToString()

let loadCode (text: string) =
    let lines = text.Split('\n')
    let mutable ln = 0
    let first = lines.[ln]
    ln <- ln + 1
    if first.Length = 0 then error "empty line"
    let lineList = first.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
    let dataSize = int lineList.[1]
    let nStrings = int lineList.[3]

    for _ in 1 .. nStrings do
        stringPool.Add(strTrans (lines.[ln].Trim().Trim('"')))
        ln <- ln + 1

    while ln < lines.Length do
        let parts = lines.[ln].Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
        ln <- ln + 1
        if parts.Length > 0 then
            let offset = int parts.[0]
            let instr = parts.[1]
            let opcode =
                match codeMap.TryGetValue instr with
                | true, v -> v
                | _ -> error (sprintf "Unknown instruction %s at %d" instr offset)
            code.Add(byte opcode)
            if opcode = JMP || opcode = JZ then
                emitWord (int parts.[3] - (offset + 1))
            elif opcode = PUSH then
                emitWord (int parts.[2])
            elif opcode = FETCH || opcode = STORE then
                emitWord (int (parts.[2].Trim('[', ']')))
    dataSize

let argv = fsi.CommandLineArgs
let name = if argv.Length > 1 then argv.[1] else "rsc/input.txt"
if not (File.Exists name) then error (sprintf "Can't open %s" name)
let dataSize = loadCode (File.ReadAllText name)
runVM dataSize
let stdout' = Console.OpenStandardOutput()
let bytes = UTF8Encoding(false).GetBytes(out.ToString())
stdout'.Write(bytes, 0, bytes.Length)
stdout'.Flush()
