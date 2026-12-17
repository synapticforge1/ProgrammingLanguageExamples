// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Cell() =
    member val Value = 0 with get, set

let foo (s: string) = printfn "%s" s

let d = Cell()
d.Value <- 10
printfn "%d" d.Value

let b = [| foo |] // a function value in an array
b.[0] "foo"

let variable = ref 3 // a ref cell is F#'s explicit reference
let mutable pointer = variable
printfn "var = %d, *pointer = %d" variable.Value pointer.Value
pointer.Value <- 42
printfn "after *pointer = 42: var = %d" variable.Value
let other = ref 7
pointer <- other
printfn "pointer rebound to other: *pointer = %d" pointer.Value

let array = [| 1; 2; 3; 7 |]
let offset = 3 // safe F# has no pointer arithmetic: an index plays the offset
printfn "element 4 through an array pointer: %d" array.[offset]

let x = Cell()
let alias = x
x.Value <- 5
printfn "alias of an object sees the change: %d" alias.Value

let arr = [| 1; 2; 3 |]
let same = arr
arr.[0] <- 99
let copy = Array.copy arr
arr.[1] <- 77
let show (a: int[]) = String.concat " " (Array.map string a)
printfn "arr = %s, alias = %s, copy = %s" (show arr) (show same) (show copy)

let nothing: Cell option = None
printfn "pointer is null: %s" (if nothing.IsNone then "true" else "false")
