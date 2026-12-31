// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first script argument when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
open System
open System.IO

exception Failed

let mutable src = "" // the statement being checked
let mutable pos = 0 // current position in it

let ch (i: int) : char = if i < src.Length then src.[i] else '\000'
let isSpace (c: char) = c = ' ' || (c >= '\t' && c <= '\r')
let isDigit (c: char) = c >= '0' && c <= '9'
let isAlpha (c: char) = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
let isAlnum (c: char) = isDigit c || isAlpha c

let at (c: char) : bool =
    if ch pos = c then
        pos <- pos + 1
        true
    else
        false

let test (s: string) : bool =
    pos + s.Length <= src.Length
    && String.CompareOrdinal(src, pos, s, 0, s.Length) = 0
    && not (isAlnum (ch (pos + s.Length)))
    && ch (pos + s.Length) <> '_'

let isWord (s: string) : bool =
    if test s then
        pos <- pos + s.Length
        true
    else
        false

let report (message: string) : unit =
    Console.Out.Write("false  " + src + "\n" + String(' ', pos + 7) + "^ " + message + "\n")
    raise Failed

let skipSpace () : unit =
    while isSpace (ch pos) do
        pos <- pos + 1

let rec expr (level: int) : unit =
    skipSpace ()
    if at '(' then
        expr 0
        if not (at ')') then report "missing close paren"
    elif level <= 4 && isWord "not" then
        expr 6
    elif test "or" || test "and" || test "not" then
        report "expected a primary, found an operator"
    elif isDigit (ch pos) then
        while isDigit (ch pos) do
            pos <- pos + 1
    elif isAlpha (ch pos) then
        while isAlnum (ch pos) || ch pos = '_' do
            pos <- pos + 1
    else
        report "expected a primary"

    // then look for zero or more valid following operators
    let mutable go = true
    while go do
        skipSpace ()
        if level <= 2 && isWord "or" then expr 3
        elif level <= 3 && isWord "and" then expr 4
        elif level <= 4 && (at '=' || at '<') then expr 5
        elif level = 5 && (ch pos = '=' || ch pos = '<') then report "non-associative"
        elif level <= 6 && (at '+' || at '-') then expr 7
        elif level <= 7 && (at '*' || at '/') then expr 8
        else go <- false

let parse (source: string) : unit =
    src <- source
    pos <- 0
    try
        expr 0
        if pos < src.Length then report "unexpected character following valid parse"
        Console.Out.Write(" true  " + src + "\n")
    with Failed -> ()

let args = fsi.CommandLineArgs |> Array.skip 1
let path = if args.Length > 0 then args.[0] else "rsc/input.txt"
for raw in File.ReadAllText(path).Split('\n') do
    let line = raw.TrimEnd('\r')
    if line.Length > 0 then parse line
Console.Out.Flush()
