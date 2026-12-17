// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
type Trit =
    | False
    | Maybe
    | True

    member t.V = match t with False -> -1 | Maybe -> 0 | True -> 1
    static member OfV v = if v > 0 then True elif v < 0 then False else Maybe

    static member (~~~) (a: Trit) = Trit.OfV(-a.V)
    static member (&&&) (a: Trit, b: Trit) = Trit.OfV(min a.V b.V)
    static member (|||) (a: Trit, b: Trit) = Trit.OfV(max a.V b.V)
    // exclusive-or: the negation of equivalence (the product)
    static member (^^^) (a: Trit, b: Trit) = Trit.OfV(-(a.V * b.V))

    // the operand form pads TRUE to five columns, as the other languages print it
    member t.Pad = match t with True -> "TRUE " | False -> "FALSE" | Maybe -> "MAYBE"
    member t.Text = match t with True -> "TRUE" | False -> "FALSE" | Maybe -> "MAYBE"

let values = [ False; True; Maybe ]

printfn "\nTrit logical inverse, '~'"
for a in values do
    printfn "  ~%s = %s" a.Pad (~~~a).Text

printfn "\nTrit logical and, '&'"
for a in values do
    for b in values do
        printfn "  %s & %s = %s" a.Pad b.Pad (a &&& b).Text

printfn "\nTrit logical or, '|'"
for a in values do
    for b in values do
        printfn "  %s | %s = %s" a.Pad b.Pad (a ||| b).Text

printfn "\nTrit logical exclusive-or, '^'"
for a in values do
    for b in values do
        printfn "  %s ^ %s = %s" a.Pad b.Pad (a ^^^ b).Text
