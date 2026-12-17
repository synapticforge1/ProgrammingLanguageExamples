// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type MyClass() =
    member this.InstanceMethod(s: string) = printfn "%s" s
    static member StaticMethod(s: string) = printfn "%s" s

let mc = MyClass()
mc.InstanceMethod("Hello instance world!")
MyClass.StaticMethod("Hello static world!")
