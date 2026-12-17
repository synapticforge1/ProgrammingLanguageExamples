// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms; the shared functions are defined here. Optional and named arguments
// exist only on type members (RC), so a static member of a type carries fun3.
type Calls =
    static member fun3(i: int, ?j: int) =
        printfn "One required argument = %d, one optional argument = %d" i (defaultArg j 0)

let fun1 () = printfn "No arguments"
let fun2 (i: int) = printfn "One argument = %d" i
let fun4 (v: int list) = printfn "Variable number of arguments = [%s]" (String.concat ", " (List.map string v))
let fun5 (i: int) = i * i
let fun6 (i: int) (f: int -> int) = f i
let fun7 (i: int) = float i / 2.0
let fun8 (x: string) = fun (y: string) -> x + " " + y

fun1 ()                          // no arguments
fun2 2                           // fixed number of arguments, one here
Calls.fun3(3)                    // optional argument, default value used here
fun4 [4; 5; 6]                   // variable number of arguments (a list)
Calls.fun3(j = 8, i = 7)         // named arguments, order unimportant
let b = false
if b then fun1 () else fun2 9    // statement context
printfn "%d" (1 + fun6 4 fun5 + 3)   // first class context within an expression
printfn "%d" (fun5 5)            // obtaining return value
printfn "%d" (int (System.Math.Round 2.6))   // built-in function
fun1 ()                          // subroutine (returns unit)
printfn "%s" ((fun7 11).ToString())
printfn "%s" (fun8 "Hello" "world")          // partial application
