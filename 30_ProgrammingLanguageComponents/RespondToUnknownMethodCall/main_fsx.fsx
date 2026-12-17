// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// F# has no method-missing hook; the dynamic operator (?) is its way to answer a name the type does not define.
type Example() =
    member _.foo() = printfn "this is foo"
    member _.bar() = printfn "this is bar"

// example?name args  calls this operator with the name; known names run the method, others are handled here.
let (?) (ex: Example) (name: string) : string list -> unit =
    fun args ->
        match name with
        | "foo" -> ex.foo ()
        | "bar" -> ex.bar ()
        | _ ->
            printfn "tried to handle unknown method %s" name
            if not (List.isEmpty args) then
                printfn "it had arguments: ('%s'%s)" (String.concat "', '" args) (if List.length args = 1 then "," else "")

let example = Example()
example?foo []
example?bar []
example?grill []
example?ding [ "dong" ]
