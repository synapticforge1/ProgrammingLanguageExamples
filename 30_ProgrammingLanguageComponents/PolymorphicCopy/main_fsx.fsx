// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type T() =
    member val myValue = "I'm a T." with get, set
    abstract Classname : unit -> string
    default _.Classname() = "T"
    abstract Speak : unit -> unit
    default this.Speak() = printfn "%s Hello %s" (this.Classname()) this.myValue
    abstract Clone : unit -> T
    default this.Clone() = T(myValue = this.myValue)

type S1() =
    inherit T()
    override _.Classname() = "S1"
    override this.Speak() = printfn "%s Meow %s" (this.Classname()) this.myValue
    override this.Clone() = S1(myValue = this.myValue) :> T

type S2() =
    inherit T()
    override _.Classname() = "S2"
    override this.Speak() = printfn "%s Woof %s" (this.Classname()) this.myValue
    override this.Clone() = S2(myValue = this.myValue) :> T

printfn "creating initial objects of types S1, S2, and T"
let a : T = S1()
a.myValue <- "Green"
a.Speak()

let b : T = S2()
b.myValue <- "Blue"
b.Speak()

let mutable u : T = T()
u.myValue <- "Purple"
u.Speak()

printfn "Making copy of a as u, colors and types should match"
u <- a.Clone()
u.Speak()
a.Speak()
printfn "Assigning new color to u, A's color should be unchanged."
u.myValue <- "Orange"
u.Speak()
a.Speak()

printfn "Assigning u to reference same object as b, colors and types should match"
u <- b
u.Speak()
b.Speak()
printfn "Assigning new color to u. Since u,b references same object b's color changes as well"
u.myValue <- "Yellow"
u.Speak()
b.Speak()
