// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// BinaryFormatter is removed from .NET 10, so the classes write their fields with BinaryWriter; works in work_fsx/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
open System
open System.IO

Console.OutputEncoding <- Text.UTF8Encoding(false)

[<AllowNullLiteral>]
type Entity() =
    member val Name = "Entity" with get, set
    abstract Tag : byte
    default _.Tag = 0uy
    member this.Print() = Console.WriteLine this.Name

type Person() as this =
    inherit Entity()
    do this.Name <- "Cletus"
    override _.Tag = 1uy

// Windows can briefly hold a deleted file, so removal retries.
let removeWork () =
    let mutable i = 0
    while i < 50 && Directory.Exists "work_fsx" do
        try Directory.Delete("work_fsx", true) with | :? IOException | :? UnauthorizedAccessException -> ()
        if Directory.Exists "work_fsx" then Threading.Thread.Sleep 20
        i <- i + 1

let objects : Entity list = [ Person(); Entity() ]
for e in objects do e.Print()

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
let path = "work_fsx/objects.dat"

do
    use stream = new FileStream(path, FileMode.Create, FileAccess.Write)
    use w = new BinaryWriter(stream)
    for e in objects do
        w.Write e.Tag
        w.Write e.Name
printfn "Serialized..."

let loaded =
    use stream = new FileStream(path, FileMode.Open, FileAccess.Read)
    use r = new BinaryReader(stream)
    [ while stream.Position < stream.Length do
        // the tag byte decides the class
        let e : Entity = if r.ReadByte() = 1uy then Person() :> Entity else Entity()
        e.Name <- r.ReadString()
        yield e ]
printfn "Unserialized..."

for e in loaded do e.Print()
removeWork ()
