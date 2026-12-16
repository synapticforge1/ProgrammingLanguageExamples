// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text.RegularExpressions

type Sexp =
    | List of Sexp list
    | Str of string
    | Int of int64
    | Num of float

let termRegex =
    Regex(@"\s*(?:(\()|(\))|(-?\d+\.\d+|-?\d+)|(""[^""]*"")|([^(^)\s]+))")

let parseSexp (sexp: string) : Sexp =
    // stack of the lists that are still open; each is kept in reverse order
    let mutable stack: Sexp list list = []
    let mutable out: Sexp list = []
    for m in termRegex.Matches sexp do
        if m.Groups.[1].Success then
            stack <- out :: stack
            out <- []
        elif m.Groups.[2].Success then
            match stack with
            | [] -> failwith "Trouble with nesting of brackets"
            | parent :: rest ->
                out <- List (List.rev out) :: parent
                stack <- rest
        elif m.Groups.[3].Success then
            let v = Double.Parse(m.Groups.[3].Value, Globalization.CultureInfo.InvariantCulture)
            out <- (if v = Math.Floor v then Int (int64 v) else Num v) :: out
        elif m.Groups.[4].Success then
            let q = m.Groups.[4].Value
            out <- Str (q.Substring(1, q.Length - 2)) :: out
        else
            out <- Str m.Groups.[5].Value :: out
    if not stack.IsEmpty then failwith "Trouble with nesting of brackets"
    List.last out

let num (d: float) = d.ToString("R", Globalization.CultureInfo.InvariantCulture)

// The parsed list as Python prints it: strings in single quotes, numbers bare.
let rec reprSexp e =
    match e with
    | List xs -> "[" + String.Join(", ", xs |> List.map reprSexp) + "]"
    | Str s -> "'" + s + "'"
    | Int n -> string n
    | Num d -> num d

let rec printSexp e =
    match e with
    | List xs -> "(" + String.Join(" ", xs |> List.map printSexp) + ")"
    | Str s when Regex.IsMatch(s, @"[\s()]") -> "\"" + s + "\""
    | Str s -> s
    | Int n -> string n
    | Num d -> num d

let sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))"

printfn "Input S-expression: '%s'" (sexp.Replace("\n", "\\n"))
let parsed = parseSexp sexp
printfn "\nParsed to Python: %s" (reprSexp parsed)
printfn "\nThen back to: '%s'" (printSexp parsed)
