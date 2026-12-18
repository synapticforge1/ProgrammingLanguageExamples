// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

// A ResizeArray of pairs keeps insertion order, like the Python dict.
let map = ResizeArray<string * string>([ ("Needs Peeling", "true") ])
let put key value =
    let i = map.FindIndex(fun (k, _) -> k = key)
    if i >= 0 then map.[i] <- (key, value) else map.Add((key, value))

for raw in File.ReadAllLines "rsc/rosetta.conf" do
    let line = raw.Trim()
    if line.Length > 0 && not (line.StartsWith "#") && not (line.StartsWith ";") then
        let space = line.IndexOf ' '
        let key = if space < 0 then line else line.Substring(0, space)
        let value = if space < 0 then "" else line.Substring(space + 1)
        match key with
        | "FULLNAME" -> put "Full Name" value
        | "FAVOURITEFRUIT" -> put "Favorite Fruit" value
        | "NEEDSPEELING" -> put "Needs Peeling" value
        | "SEEDSREMOVED" -> put "Seeds Removed" value
        | "OTHERFAMILY" ->
            let items = value.Split(',') |> Array.map (fun s -> "'" + s.Trim() + "'")
            put "Other Family" ("[" + String.Join(", ", items) + "]")
        | _ -> printfn "Encountered unexpected key %s=%s" key value

for (key, value) in map do
    printfn "%s:" key
    printfn "%s" value
    printfn ""
