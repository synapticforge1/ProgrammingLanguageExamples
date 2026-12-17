// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type MyClass() =
    static member val Name2 = 2 with get, set // Class attribute
    member val Name1 = 0 with get, set // Instance attribute
    member this.SomeMethod() =
        this.Name1 <- 1
        MyClass.Name2 <- 3

type MyOtherClass(name: string, ?gender: string, ?age: int) =
    do MyOtherClass.Increment()
    member val Name = name
    member val Gender = defaultArg gender "Male"
    member val Age = (match age with Some a -> string a | None -> "-")
    static member val Count = 0 with get, set // Population of MyOtherClass objects
    static member Increment() = MyOtherClass.Count <- MyOtherClass.Count + 1

let myclass = MyClass() // class name, invoked as a constructor
myclass.SomeMethod()

let person1 = MyOtherClass("John")
printfn "Name: %s\tGender: %s\tAge: %s" person1.Name person1.Gender person1.Age
printfn ""

let person2 = MyOtherClass("Jane", "Female", 23)
printfn "Name: %s\tGender: %s\tAge: %s" person2.Name person2.Gender person2.Age
