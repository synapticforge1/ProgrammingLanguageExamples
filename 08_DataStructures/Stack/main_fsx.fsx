// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_rs.rs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// An immutable stack: a list whose head is the top.
type Stack<'T> = Stack of 'T list

module Stack =
    let empty = Stack []
    let isEmpty (Stack xs) = List.isEmpty xs
    let push x (Stack xs) = Stack (x :: xs)
    let pop (Stack xs) =
        match xs with
        | x :: rest -> Some (x, Stack rest)
        | [] -> None

let tf (b: bool) = if b then "true" else "false"

let mutable s = Stack.empty
printfn "empty: %s" (tf (Stack.isEmpty s))
for i in 1 .. 3 do
    s <- Stack.push i s
    printfn "push %d" i
printfn "empty: %s" (tf (Stack.isEmpty s))
while not (Stack.isEmpty s) do
    match Stack.pop s with
    | Some (v, rest) ->
        printfn "pop %d" v
        s <- rest
    | None -> ()
printfn "empty: %s" (tf (Stack.isEmpty s))
