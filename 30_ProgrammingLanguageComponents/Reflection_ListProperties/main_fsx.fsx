// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// .NET reflection lists the properties, public and non-public, including the inherited public ones; sorted by name.
open System
open System.Reflection

type BaseExample(baseProp: string) =
    member _.BaseProp = baseProp
    member _.ProtectedProp = "inherited protected value"

type Example(prop1: string, prop2: int, baseProp: string) =
    inherit BaseExample(baseProp)
    member _.Prop1 = prop1
    member _.Prop2 = prop2
    member private _.PrivateProp = "private value"
    member _.Prop3 = "property without backing field"
    member val Prop4 = lazy ("delegated value") with get

let example = Example("abc", 1, "inherited public value")
let flags = BindingFlags.Public ||| BindingFlags.NonPublic ||| BindingFlags.Instance

typeof<Example>.GetProperties(flags)
|> Array.sortWith (fun a b -> String.CompareOrdinal(a.Name, b.Name))
|> Array.iter (fun p ->
    let v = p.GetValue(example, null)
    let shown = match v with :? Lazy<string> as l -> l.Value | _ -> string v
    printfn "%-13s -> %s" p.Name shown)
