// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared output format (a Fibonacci with fib 1 = fib 2 = 1). See ATTRIBUTION.md.
// Z combinator. Nigel Galloway: March 5th., 2024
type Mu<'T> = { eval: Mu<'T> -> ('T -> 'T) }
let Z f = let g = { eval = fun x -> fun v -> (f (x.eval x)) v } in (g.eval g)
let fibonacci=function 0->1 |x->let fibonacci f= function 0->0 |1->1 |x->f(x - 1) + f(x - 2) in Z fibonacci x
let factorial n=let factorial f=function 0->1 |x->x*f(x-1) in Z factorial n
printfn "Factorial(1..10)   : %s" (String.concat "  " [for i in 1..10 -> string (factorial i)])
printfn "Fibonacci(1..10)   : %s" (String.concat "  " [for i in 1..10 -> string (fibonacci i)])
