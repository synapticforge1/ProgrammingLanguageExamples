// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
open System
open System.Collections.Generic
open System.IO
open System.Text

let maxIncludeDepth = 5
let constants = Dictionary<string, string>()
let macros = Dictionary<string, string[] * string>()
let output = StringBuilder()

let isWord (c: char) = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c = '_'
let isIdentStart (c: char) = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c = '_'
let isParamChar (c: char) = isWord c || c = '.' || c = ',' || c = ' ' || c = '\t'

let fail (message: string) : unit =
    eprintfn "%s" message
    exit 1

// #include "file" -> file name, or null
let matchInclude (line: string) : string =
    if not (line.StartsWith("#include", StringComparison.Ordinal)) then null
    else
        let n = line.Length
        let mutable i = 8
        if i >= n || (line.[i] <> ' ' && line.[i] <> '\t') then null
        else
            while i < n && (line.[i] = ' ' || line.[i] = '\t') do i <- i + 1
            if i >= n || line.[i] <> '"' then null
            else
                i <- i + 1
                let b = i
                if i >= n || not (isIdentStart line.[i]) then null
                else
                    while i < n && (isWord line.[i] || line.[i] = '.' || line.[i] = '/') do i <- i + 1
                    if i >= n || line.[i] <> '"' then null
                    else
                        let name = line.Substring(b, i - b)
                        i <- i + 1
                        while i < n && (line.[i] = ' ' || line.[i] = '\t') do i <- i + 1
                        if i = n then name else null

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> (name, params or null, expr)
let matchDefine (line: string) : (string * string * string) option =
    if not (line.StartsWith("#define", StringComparison.Ordinal)) then None
    else
        let n = line.Length
        let mutable i = 7
        if i >= n || (line.[i] <> ' ' && line.[i] <> '\t') then None
        else
            while i < n && (line.[i] = ' ' || line.[i] = '\t') do i <- i + 1
            if i >= n || not (isIdentStart line.[i]) then None
            else
                let b = i
                while i < n && isWord line.[i] do i <- i + 1
                let name = line.Substring(b, i - b)
                let mutable ps : string = null
                let mutable ok = true
                if i < n && line.[i] = '(' then
                    i <- i + 1
                    let pb = i
                    while i < n && isParamChar line.[i] do i <- i + 1
                    if i >= n || line.[i] <> ')' then ok <- false
                    else
                        ps <- line.Substring(pb, i - pb)
                        i <- i + 1
                if not ok || i >= n || line.[i] <> ' ' then None
                else
                    while i < n && line.[i] = ' ' do i <- i + 1
                    Some (name, ps, line.Substring(i))

let parseParameters (ps: string) : string[] =
    ps.Split(',') |> Array.map (fun p -> p.Trim())

// Replaces whole words by f(word), or keeps the word when f gives null.
let mapWords (text: string) (f: string -> string) : string =
    let res = StringBuilder()
    let mutable i = 0
    while i < text.Length do
        if isWord text.[i] then
            let mutable j = i
            while j < text.Length && isWord text.[j] do j <- j + 1
            let w = text.Substring(i, j - i)
            let r = f w
            res.Append(if isNull r then w else r) |> ignore
            i <- j
        else
            res.Append(text.[i]) |> ignore
            i <- i + 1
    res.ToString()

let expandCall (name: string) (paramText: string) (original: string) : string =
    let args = parseParameters paramText
    match macros.TryGetValue name with
    | true, (ps, expr) when ps.Length = args.Length ->
        let body = mapWords expr (fun w ->
            let k = Array.FindLastIndex(ps, fun p -> p = w)
            if k >= 0 then args.[k] else null)
        mapWords body (fun w ->
            match constants.TryGetValue w with
            | true, c -> c
            | _ -> null)
    | _ -> original

let expandLiteral (text: string) : string =
    let res = StringBuilder()
    let n = text.Length
    let mutable i = 0
    while i < n do
        if text.[i] = '#' then
            let mutable j = i + 1
            let mutable handled = false
            if j < n && isIdentStart text.[j] then
                while j < n && isWord text.[j] do j <- j + 1
                let name = text.Substring(i + 1, j - i - 1)
                if j < n && text.[j] = '(' then
                    j <- j + 1
                    let b = j
                    while j < n && isParamChar text.[j] do j <- j + 1
                    if j + 1 < n && text.[j] = ')' && text.[j + 1] = '#' then
                        res.Append(expandCall name (text.Substring(b, j - b)) (text.Substring(i, j + 2 - i))) |> ignore
                        i <- j + 2
                        handled <- true
            if not handled then
                res.Append('#') |> ignore
                i <- i + 1
        else
            res.Append(text.[i]) |> ignore
            i <- i + 1
    res.ToString()

let rec preprocess (source: string) (depth: int) : unit =
    let lines = ResizeArray<string>(source.Split('\n'))
    let endsWithNewline = source.EndsWith("\n")
    if lines.[lines.Count - 1].Length = 0 then lines.RemoveAt(lines.Count - 1)
    for n in 0 .. lines.Count - 1 do
        let line = lines.[n]
        let inc = matchInclude line
        if not (isNull inc) then
            if depth + 1 > maxIncludeDepth then fail "maximum include depth reached"
            preprocess (File.ReadAllText inc) (depth + 1)
        else
            match matchDefine line with
            | Some (name, ps, expr) ->
                if isNull ps then
                    if constants.ContainsKey name then fail (sprintf "illegal constant redefinition '%s'" name)
                    constants.[name] <- expr
                else
                    if macros.ContainsKey name then fail (sprintf "illegal macro redefinition '%s'" name)
                    macros.[name] <- (parseParameters ps, expr)
            | None ->
                output.Append(expandLiteral line) |> ignore
                if n < lines.Count - 1 || endsWithNewline then output.Append('\n') |> ignore

let argv = fsi.CommandLineArgs
// fsi.CommandLineArgs holds the script name first, then the script's own arguments
let infile = if argv.Length > 1 then argv.[1] else "rsc/input.txt"
preprocess (File.ReadAllText infile) 0
Console.Out.Write(output.ToString())
Console.Out.Flush()
