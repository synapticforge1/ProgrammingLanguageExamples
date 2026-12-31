// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

let ndIdent, ndString, ndInteger, ndSequence, ndIf, ndPrtc, ndPrts, ndPrti, ndWhile = 0, 1, 2, 3, 4, 5, 6, 7, 8
let ndAssign, ndNegate, ndNot, ndMul, ndDiv, ndMod, ndAdd, ndSub, ndLss = 9, 10, 11, 12, 13, 14, 15, 16, 17
let ndLeq, ndGtr, ndGeq, ndEql, ndNeq, ndAnd, ndOr = 18, 19, 20, 21, 22, 23, 24

// Ordered like the node type numbers above
let names =
    [| "Identifier"; "String"; "Integer"; "Sequence"; "If"; "Prtc"; "Prts"; "Prti"; "While"
       "Assign"; "Negate"; "Not"; "Multiply"; "Divide"; "Mod"; "Add"; "Subtract"; "Less"; "LessEqual"
       "Greater"; "GreaterEqual"; "Equal"; "NotEqual"; "And"; "Or" |]

type Tree =
    { NodeType: int
      Left: Tree option
      Right: Tree option
      Value: int }

let stringPool = ResizeArray<string>()
let globalNames = ResizeArray<string>()
let globalValues = ResizeArray<int>()
let out = StringBuilder()
let mutable lines: string[] = [||]
let mutable lineNo = 0

let flush () =
    let bytes = UTF8Encoding(false).GetBytes(out.ToString())
    use so = Console.OpenStandardOutput()
    so.Write(bytes, 0, bytes.Length)
    so.Flush()

let error (msg: string) : 'a =
    out.Append("error: " + msg + "\n") |> ignore
    flush ()
    exit 1

let b2i b = if b then 1 else 0

let rec interp (x: Tree option) : int =
    match x with
    | None -> 0
    | Some x ->
        let nt = x.NodeType
        let l () = interp x.Left
        let r () = interp x.Right
        if nt = ndInteger then x.Value
        elif nt = ndIdent then globalValues.[x.Value]
        elif nt = ndString then x.Value
        elif nt = ndAssign then
            let v = r ()
            globalValues.[x.Left.Value.Value] <- v
            v
        elif nt = ndAdd then l () + r ()
        elif nt = ndSub then l () - r ()
        elif nt = ndMul then l () * r ()
        elif nt = ndDiv then l () / r ()
        elif nt = ndMod then l () % r ()
        elif nt = ndLss then (let a = l () in let b = r () in b2i (a < b))
        elif nt = ndGtr then (let a = l () in let b = r () in b2i (a > b))
        elif nt = ndLeq then (let a = l () in let b = r () in b2i (a <= b))
        elif nt = ndGeq then (let a = l () in let b = r () in b2i (a >= b))
        elif nt = ndEql then (let a = l () in let b = r () in b2i (a = b))
        elif nt = ndNeq then (let a = l () in let b = r () in b2i (a <> b))
        elif nt = ndAnd then b2i (l () <> 0 && r () <> 0)
        elif nt = ndOr then b2i (l () <> 0 || r () <> 0)
        elif nt = ndNegate then -(l ())
        elif nt = ndNot then b2i (l () = 0)
        elif nt = ndIf then
            if l () <> 0 then interp x.Right.Value.Left |> ignore
            else interp x.Right.Value.Right |> ignore
            0
        elif nt = ndWhile then
            while l () <> 0 do
                r () |> ignore
            0
        elif nt = ndPrtc then
            out.Append(char (l ())) |> ignore
            0
        elif nt = ndPrti then
            out.Append(l ()) |> ignore
            0
        elif nt = ndPrts then
            out.Append(stringPool.[l ()]) |> ignore
            0
        elif nt = ndSequence then
            l () |> ignore
            r () |> ignore
            0
        else error (sprintf "interp: unknown tree type %d" nt)

let getEnumValue (name: string) =
    let i = Array.IndexOf(names, name)
    if i < 0 then error ("Unknown token " + name) else i

let fetchStringOffset (st: string) =
    let sb = StringBuilder()
    let mutable i = 1
    while i < st.Length - 1 do
        if st.[i] = '\\' && i + 2 < st.Length && st.[i + 1] = 'n' then
            sb.Append('\n') |> ignore
            i <- i + 1
        elif st.[i] = '\\' && i + 2 < st.Length && st.[i + 1] = '\\' then
            sb.Append('\\') |> ignore
            i <- i + 1
        else
            sb.Append(st.[i]) |> ignore
        i <- i + 1
    let s = sb.ToString()
    let idx = stringPool.IndexOf s
    if idx >= 0 then idx
    else
        stringPool.Add s
        stringPool.Count - 1

let fetchVarOffset (name: string) =
    let idx = globalNames.IndexOf name
    if idx >= 0 then idx
    else
        globalNames.Add name
        globalValues.Add 0
        globalNames.Count - 1

let rec loadAst () : Tree option =
    if lineNo >= lines.Length then None
    else
        let yytext = lines.[lineNo].TrimEnd()
        lineNo <- lineNo + 1
        // get first token
        let tok = yytext.Split(' ').[0]
        if tok.[0] = ';' then None
        else
            let nodeType = getEnumValue tok
            // if there is extra data, get it
            let p = yytext.Substring(tok.Length).Trim()
            if p.Length > 0 then
                let n =
                    if nodeType = ndIdent then fetchVarOffset p
                    elif nodeType = ndInteger then int p
                    elif nodeType = ndString then fetchStringOffset p
                    else error ("Unknown node type: " + p)
                Some { NodeType = nodeType; Left = None; Right = None; Value = n }
            else
                let left = loadAst ()
                let right = loadAst ()
                Some { NodeType = nodeType; Left = left; Right = right; Value = 0 }

let args = fsi.CommandLineArgs
let fn = if args.Length > 1 then args.[1] else "rsc/input.txt"
if not (File.Exists fn) then error ("Can't open " + fn)
lines <- File.ReadAllLines fn
interp (loadAst ()) |> ignore
flush ()
