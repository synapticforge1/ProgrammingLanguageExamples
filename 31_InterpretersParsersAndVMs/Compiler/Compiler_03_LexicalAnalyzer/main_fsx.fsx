// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

let allSyms =
    [| "End_of_input"; "Op_multiply"; "Op_divide"; "Op_mod"; "Op_add"; "Op_subtract"
       "Op_negate"; "Op_not"; "Op_less"; "Op_lessequal"; "Op_greater"; "Op_greaterequal"
       "Op_equal"; "Op_notequal"; "Op_assign"; "Op_and"; "Op_or"; "Keyword_if"
       "Keyword_else"; "Keyword_while"; "Keyword_print"; "Keyword_putc"; "LeftParen"
       "RightParen"; "LeftBrace"; "RightBrace"; "Semicolon"; "Comma"; "Identifier"
       "Integer"; "String" |]

let tkEOI, tkMul, tkDiv, tkMod, tkAdd, tkSub, tkNot = 0, 1, 2, 3, 4, 5, 7
let tkLss, tkLeq, tkGtr, tkGeq, tkEq, tkNeq, tkAssign = 8, 9, 10, 11, 12, 13, 14
let tkAnd, tkOr, tkIf, tkElse, tkWhile, tkPrint, tkPutc = 15, 16, 17, 18, 19, 20, 21
let tkLparen, tkRparen, tkLbrace, tkRbrace, tkSemi, tkComma = 22, 23, 24, 25, 26, 27
let tkIdent, tkInteger, tkString = 28, 29, 30

type Tok = { Tok: int; Line: int; Col: int; N: int; Text: string }

let mutable src = ""
let mutable pos = 0
let mutable theCh = 32 // dummy first char - but it must be a space; -1 means end of input
let mutable theCol = 0
let mutable theLine = 1

let mk tok line col = { Tok = tok; Line = line; Col = col; N = 0; Text = "" }

// show error and exit
let error (line: int) (col: int) (msg: string) : 'a =
    printfn "%d %d %s" line col msg
    exit 1

// get the next character from the input
let nextCh () =
    if pos < src.Length then
        theCh <- int src.[pos]
        pos <- pos + 1
    else
        theCh <- -1
    theCol <- theCol + 1
    if theCh = 10 then
        theLine <- theLine + 1
        theCol <- 0
    theCh

let isDigit c = c >= 48 && c <= 57
let isAlnum c = isDigit c || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
let isSpace c = c = 32 || (c >= 9 && c <= 13)

let keyword text =
    match text with
    | "if" -> tkIf
    | "else" -> tkElse
    | "print" -> tkPrint
    | "putc" -> tkPutc
    | "while" -> tkWhile
    | _ -> -1

let symbol c =
    match char c with
    | '{' -> tkLbrace
    | '}' -> tkRbrace
    | '(' -> tkLparen
    | ')' -> tkRparen
    | '+' -> tkAdd
    | '-' -> tkSub
    | '*' -> tkMul
    | '%' -> tkMod
    | ';' -> tkSemi
    | ',' -> tkComma
    | _ -> -1

// 'x' - character constants
let charLit errLine errCol =
    nextCh () |> ignore // skip opening quote
    let mutable n = theCh
    if theCh = int '\'' then
        error errLine errCol "empty character constant"
    elif theCh = int '\\' then
        nextCh () |> ignore
        if theCh = int 'n' then n <- 10
        elif theCh = int '\\' then n <- 92
        else error errLine errCol "unknown escape sequence"
    if nextCh () <> int '\'' then
        error errLine errCol "multi-character constant"
    nextCh () |> ignore
    { mk tkInteger errLine errCol with N = n }

// "string" (the text keeps its escapes, as the task output shows them)
let stringLit start errLine errCol =
    let first = pos // index after the opening quote
    while nextCh () <> start do
        if theCh = -1 then error errLine errCol "EOF while scanning string literal"
        if theCh = 10 then error errLine errCol "EOL while scanning string literal"
        if theCh = int '\\' then
            nextCh () |> ignore
            if theCh <> int 'n' && theCh <> int '\\' then error errLine errCol "escape sequence unknown"
    let text = src.Substring(first, pos - 1 - first)
    nextCh () |> ignore
    { mk tkString errLine errCol with Text = text }

// handle identifiers and integers
let identOrInt errLine errCol =
    let mutable isNumber = true
    let text = StringBuilder()
    while isAlnum theCh || theCh = int '_' do
        text.Append(char theCh) |> ignore
        if not (isDigit theCh) then isNumber <- false
        nextCh () |> ignore
    if text.Length = 0 then error errLine errCol "ident_or_int: unrecognized character"
    let s = text.ToString()
    if isDigit (int s.[0]) then
        if not isNumber then error errLine errCol ("invalid number: " + s)
        { mk tkInteger errLine errCol with N = int s }
    else
        let k = keyword s
        if k >= 0 then mk k errLine errCol
        else { mk tkIdent errLine errCol with Text = s }

// look ahead for '>=', etc.
let follow expect ifyes ifno errLine errCol =
    if nextCh () = int expect then
        nextCh () |> ignore
        mk ifyes errLine errCol
    else
        if ifno = tkEOI then error errLine errCol "follow: unrecognized character"
        mk ifno errLine errCol

// return the next token
let gettok () =
    let mutable result = None
    while result.IsNone do
        while isSpace theCh do nextCh () |> ignore
        let errLine = theLine
        let errCol = theCol
        if theCh = -1 then result <- Some (mk tkEOI errLine errCol)
        elif theCh = int '/' then
            if nextCh () <> int '*' then
                result <- Some (mk tkDiv errLine errCol)
            else
                // comment found
                nextCh () |> ignore
                let mutable closed = false
                while not closed do
                    if theCh = int '*' then
                        if nextCh () = int '/' then
                            nextCh () |> ignore
                            closed <- true
                    elif theCh = -1 then error errLine errCol "EOF in comment"
                    else nextCh () |> ignore
        elif theCh = int '\'' then result <- Some (charLit errLine errCol)
        elif theCh = int '<' then result <- Some (follow '=' tkLeq tkLss errLine errCol)
        elif theCh = int '>' then result <- Some (follow '=' tkGeq tkGtr errLine errCol)
        elif theCh = int '=' then result <- Some (follow '=' tkEq tkAssign errLine errCol)
        elif theCh = int '!' then result <- Some (follow '=' tkNeq tkNot errLine errCol)
        elif theCh = int '&' then result <- Some (follow '&' tkAnd tkEOI errLine errCol)
        elif theCh = int '|' then result <- Some (follow '|' tkOr tkEOI errLine errCol)
        elif theCh = int '"' then result <- Some (stringLit theCh errLine errCol)
        else
            let sym = symbol theCh
            if sym >= 0 then
                nextCh () |> ignore
                result <- Some (mk sym errLine errCol)
            else
                result <- Some (identOrInt errLine errCol)
    result.Value

let argv = fsi.CommandLineArgs
let inName = if argv.Length > 1 then argv.[1] else "rsc/input.txt"
src <- File.ReadAllText inName
let mutable fin = false
while not fin do
    let t = gettok ()
    let mutable out = sprintf "%5d  %5d %-14s" t.Line t.Col allSyms.[t.Tok]
    if t.Tok = tkInteger then out <- out + sprintf " %d" t.N
    elif t.Tok = tkIdent then out <- out + " " + t.Text
    elif t.Tok = tkString then out <- out + " \"" + t.Text + "\""
    printfn "%s" out
    if t.Tok = tkEOI then fin <- true
