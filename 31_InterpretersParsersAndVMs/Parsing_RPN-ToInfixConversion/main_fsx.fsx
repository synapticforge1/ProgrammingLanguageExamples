// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data, output format and the current F# (the tree is printed as a minimal-parentheses string, not a token sequence; a small fold adds the per-token trace in main_py's format, D56). See ATTRIBUTION.md.
type ast =
    | Num  of int
    | Add  of ast * ast | Sub  of ast * ast
    | Mul  of ast * ast | Div  of ast * ast
    | Exp  of ast * ast

let (|Int|_|) (s: string) = match System.Int32.TryParse s with | (true, v) -> Some(v) | (false, _) -> None

let rec parse =
    function
    | [] -> failwith "Not enough tokens"
    | (Int head)::tail -> (Num(head), tail)
    | op::tail ->
        let (left, rest1) = parse tail
        let (right, rest2) = parse rest1
        match op with
        | "+" -> (Add (right, left)), rest2
        | "-" -> (Sub (right, left)), rest2
        | "*" -> (Mul (right, left)), rest2
        | "/" -> (Div (right, left)), rest2
        | "^" -> (Exp (right, left)), rest2
        | _ -> failwith ("unknown op: " + op)

let rec infix p x : string =
    let brackets (x : ast) = "(" + infix 0 x + ")"
    let left op context l r = infix context l + " " + op + " " + infix context r
    let right op context l r = brackets l + " " + op + " " + infix context r
    match x with
    | Num (n) -> n.ToString()
    | Add (l, r) when p <= 2 -> left "+" 2 l r
    | Sub (l, r) when p <= 2 -> left "-" 2 l r
    | Mul (l, r) when p <= 3 -> left "*" 3 l r
    | Div (l, r) when p <= 3 -> left "/" 3 l r
    | Exp (Exp(ll, lr), r)   -> right "^" 4 (Exp(ll,lr)) r
    | Exp (l, r)             -> left "^" 4 l r
    | _ -> brackets x

let rec repr (x: ast) : string =
    let node op l r = "Node(" + repr r + ",'" + op + "'," + repr l + ")"
    match x with
    | Num n -> "'" + n.ToString() + "'"
    | Add (l, r) -> node "+" l r
    | Sub (l, r) -> node "-" l r
    | Mul (l, r) -> node "*" l r
    | Div (l, r) -> node "/" l r
    | Exp (l, r) -> node "^" l r

// the stack after each token, in main_py's format (head of the list is the top of the stack)
let trace (tokens: string[]) =
    printfn "TOKEN  STACK"
    let mutable stack : ast list = []
    for tok in tokens do
        match tok, stack with
        | Int n, _ -> stack <- Num n :: stack
        | "+", b :: a :: rest -> stack <- Add (a, b) :: rest
        | "-", b :: a :: rest -> stack <- Sub (a, b) :: rest
        | "*", b :: a :: rest -> stack <- Mul (a, b) :: rest
        | "/", b :: a :: rest -> stack <- Div (a, b) :: rest
        | "^", b :: a :: rest -> stack <- Exp (a, b) :: rest
        | _ -> failwith ("bad token: " + tok)
        printfn "%s[%s]" (tok.PadRight 7) (String.concat ", " (stack |> List.rev |> List.map repr))

let convert (input: string) =
    let argv = input.Split(' ')
    trace argv
    let (tree, rest) =
        argv |> Array.rev |> Seq.toList |> parse
    match rest with
    | [] -> ()
    | _ -> failwith ("not a valid RPN expression (excess tokens): " + System.String.Join(" ", argv))
    printfn "Input:  %s" input
    printfn "Output: %s" (infix 0 tree)

convert "3 4 2 * 1 5 - 2 3 ^ ^ / +"
printfn ""
convert "1 2 + 3 4 + ^ 5 6 + ^"
