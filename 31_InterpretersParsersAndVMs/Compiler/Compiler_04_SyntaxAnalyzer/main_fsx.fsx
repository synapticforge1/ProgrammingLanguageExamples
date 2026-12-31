// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
open System
open System.IO
open System.Text
open System.Text.RegularExpressions

let tkEOI = 0
let tkSub = 5
let tkAdd = 4
let tkNegate = 6
let tkNot = 7
let tkAssign = 14
let tkIf = 17
let tkElse = 18
let tkWhile = 19
let tkPrint = 20
let tkPutc = 21
let tkLparen = 22
let tkRparen = 23
let tkLbrace = 24
let tkRbrace = 25
let tkSemi = 26
let tkComma = 27
let tkIdent = 28
let tkInteger = 29
let tkString = 30

let ndIdent = 0
let ndString = 1
let ndInteger = 2
let ndSequence = 3
let ndIf = 4
let ndPrtc = 5
let ndPrts = 6
let ndPrti = 7
let ndWhile = 8
let ndAssign = 9
let ndNegate = 10
let ndNot = 11

let tokenNames =
    [| "End_of_input"; "Op_multiply"; "Op_divide"; "Op_mod"; "Op_add"; "Op_subtract"; "Op_negate"; "Op_not"
       "Op_less"; "Op_lessequal"; "Op_greater"; "Op_greaterequal"; "Op_equal"; "Op_notequal"; "Op_assign"
       "Op_and"; "Op_or"; "Keyword_if"; "Keyword_else"; "Keyword_while"; "Keyword_print"; "Keyword_putc"
       "LeftParen"; "RightParen"; "LeftBrace"; "RightBrace"; "Semicolon"; "Comma"; "Identifier"; "Integer"; "String" |]

let nodeNames =
    [| "Identifier"; "String"; "Integer"; "Sequence"; "If"; "Prtc"; "Prts"; "Prti"; "While"; "Assign"; "Negate"
       "Not"; "Multiply"; "Divide"; "Mod"; "Add"; "Subtract"; "Less"; "LessEqual"; "Greater"; "GreaterEqual"
       "Equal"; "NotEqual"; "And"; "Or" |]

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
let precedence =
    [| -1; 13; 13; 13; 12; 12; 14; 14; 10; 10; 10; 10; 9; 9; -1; 5; 4
       -1; -1; -1; -1; -1; -1; -1; -1; -1; -1; -1; -1; -1; -1 |]
// node type made for each binary operator token
let binaryNode = [| -1; 12; 13; 14; 15; 16; -1; -1; 17; 18; 19; 20; 21; 22; -1; 23; 24 |]

let isBinary t = precedence.[t] >= 4 && precedence.[t] <= 13

type Token = { Tok: int; ErrLn: int; ErrCol: int; Text: string }

type Tree = { NodeType: int; Left: Tree option; Right: Tree option; Value: string }

let reportError (line: int) (col: int) (msg: string) : 'a =
    eprintfn "(%d, %d) error : %s" line col msg
    exit 1

let tokens = ResizeArray<Token>()
let mutable pos = 0
let mutable token = { Tok = tkEOI; ErrLn = 0; ErrCol = 0; Text = "" }

let loadTokens (text: string) =
    let re = Regex(@"^\s*(\d+)\s+(\d+)\s+(\S+)\s*(.*)$")
    for raw in text.Split('\n') do
        let line = raw.TrimEnd()
        if line.Trim().Length > 0 then
            let m = re.Match line
            if not m.Success then reportError 0 0 ("Bad line " + line)
            let tok = Array.IndexOf(tokenNames, m.Groups.[3].Value)
            if tok < 0 then reportError 0 0 ("Unknown token " + m.Groups.[3].Value)
            tokens.Add { Tok = tok; ErrLn = int m.Groups.[1].Value; ErrCol = int m.Groups.[2].Value; Text = m.Groups.[4].Value }

let getTok () =
    if pos < tokens.Count then
        token <- tokens.[pos]
        pos <- pos + 1
    else
        token <- { Tok = tkEOI; ErrLn = 0; ErrCol = 0; Text = "" }

let makeNode typ left right = Some { NodeType = typ; Left = left; Right = right; Value = "" }
let makeLeaf typ value = Some { NodeType = typ; Left = None; Right = None; Value = value }

let expect (msg: string) (s: int) =
    if token.Tok = s then getTok ()
    else
        reportError token.ErrLn token.ErrCol
            (sprintf "%s: Expecting '%s', found '%s'" msg tokenNames.[s] tokenNames.[token.Tok])

let rec expr (p: int) : Tree option =
    let mutable x = None
    if token.Tok = tkLparen then
        x <- parenExpr ()
    elif token.Tok = tkSub || token.Tok = tkAdd then
        let op = token.Tok
        getTok ()
        let node = expr precedence.[tkNegate]
        x <- if op = tkSub then makeNode ndNegate node None else node
    elif token.Tok = tkNot then
        getTok ()
        x <- makeNode ndNot (expr precedence.[tkNot]) None
    elif token.Tok = tkIdent then
        x <- makeLeaf ndIdent token.Text
        getTok ()
    elif token.Tok = tkInteger then
        x <- makeLeaf ndInteger token.Text
        getTok ()
    else
        reportError token.ErrLn token.ErrCol (sprintf "Expecting a primary, found: %s" tokenNames.[token.Tok])
    while isBinary token.Tok && precedence.[token.Tok] >= p do
        let op = token.Tok
        getTok ()
        let node = expr (precedence.[op] + 1)
        x <- makeNode binaryNode.[op] x node
    x

and parenExpr () : Tree option =
    expect "parenExpr" tkLparen
    let t = expr 0
    expect "parenExpr" tkRparen
    t

let rec stmt () : Tree option =
    let mutable t = None
    if token.Tok = tkIf then
        getTok ()
        let e = parenExpr ()
        let s = stmt ()
        let mutable s2 = None
        if token.Tok = tkElse then
            getTok ()
            s2 <- stmt ()
        t <- makeNode ndIf e (makeNode ndIf s s2)
    elif token.Tok = tkPutc then
        getTok ()
        let e = parenExpr ()
        t <- makeNode ndPrtc e None
        expect "Putc" tkSemi
    elif token.Tok = tkPrint then
        getTok ()
        expect "Print" tkLparen
        let mutable go = true
        while go do
            let e =
                if token.Tok = tkString then
                    let leaf = makeLeaf ndString token.Text
                    getTok ()
                    makeNode ndPrts leaf None
                else
                    makeNode ndPrti (expr 0) None
            t <- makeNode ndSequence t e
            if token.Tok <> tkComma then go <- false else getTok ()
        expect "Print" tkRparen
        expect "Print" tkSemi
    elif token.Tok = tkSemi then
        getTok ()
    elif token.Tok = tkIdent then
        let v = makeLeaf ndIdent token.Text
        getTok ()
        expect "assign" tkAssign
        let e = expr 0
        t <- makeNode ndAssign v e
        expect "assign" tkSemi
    elif token.Tok = tkWhile then
        getTok ()
        let e = parenExpr ()
        let s = stmt ()
        t <- makeNode ndWhile e s
    elif token.Tok = tkLbrace then
        getTok ()
        while token.Tok <> tkRbrace && token.Tok <> tkEOI do
            t <- makeNode ndSequence t (stmt ())
        expect "Lbrace" tkRbrace
    elif token.Tok = tkEOI then
        ()
    else
        reportError token.ErrLn token.ErrCol (sprintf "expecting start of statement, found '%s'" tokenNames.[token.Tok])
    t

let parse () : Tree option =
    let mutable t = None
    getTok ()
    t <- makeNode ndSequence t (stmt ())
    while token.Tok <> tkEOI do
        t <- makeNode ndSequence t (stmt ())
    t

let rec prtAst (t: Tree option) (o: StringBuilder) =
    match t with
    | None -> o.Append(";\n") |> ignore
    | Some n ->
        if n.NodeType = ndIdent || n.NodeType = ndInteger || n.NodeType = ndString then
            o.Append(nodeNames.[n.NodeType].PadRight 14).Append(n.Value).Append('\n') |> ignore
        else
            o.Append(nodeNames.[n.NodeType]).Append('\n') |> ignore
            prtAst n.Left o
            prtAst n.Right o

let argv = fsi.CommandLineArgs
let inName = if argv.Length > 1 then argv.[1] else "rsc/input.txt"
loadTokens (File.ReadAllText inName)
let sb = StringBuilder()
prtAst (parse ()) sb
let bytes = UTF8Encoding(false).GetBytes(sb.ToString())
let out = Console.OpenStandardOutput()
out.Write(bytes, 0, bytes.Length)
out.Flush()
