// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses .NET reflection: the methods of MyClass and its base class, sorted by name; the methods inherited from System.Object are left out.
// F# has no protected members here, so myProtectedMethod is private; the compiled IL gives F# private members assembly (internal) access, which is what reflection reports.
open System
open System.Reflection

type MySuperClass() =
    member this.MySuperClassMethod() = ()

type MyClass() =
    inherit MySuperClass()
    member this.MyPublicMethod() = ()
    member internal this.MyInternalMethod() = ()
    member private this.MyProtectedMethod() = ()
    member private this.MyPrivateMethod() = ()

let visibility (m: MethodInfo) =
    if m.IsPublic then "public"
    elif m.IsAssembly then "internal"
    elif m.IsFamily then "protected"
    else "private"

let flags = BindingFlags.Instance ||| BindingFlags.Static ||| BindingFlags.Public ||| BindingFlags.NonPublic
let methods =
    typeof<MyClass>.GetMethods(flags)
    |> Array.filter (fun m -> m.DeclaringType <> typeof<obj>)
    |> Array.sortWith (fun a b -> String.CompareOrdinal(a.Name, b.Name))

printfn "List of methods declared in MyClass and its superclasses:\n"
for m in methods do
    printfn "%s, %s" m.Name (visibility m)
