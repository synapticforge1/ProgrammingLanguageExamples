// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Collections.Generic
open System.Text
open System.Text.Json

Console.OutputEncoding <- UTF8Encoding(false)

let sample = Dictionary<string, obj>()
sample.["blue"] <- box [| 1; 2 |]
sample.["ocean"] <- box "water"
Console.WriteLine(JsonSerializer.Serialize(sample))

use doc = JsonDocument.Parse("""{ "foo": 1, "bar": [10, "apples"] }""")
let data = doc.RootElement
Console.WriteLine("foo = " + string (data.GetProperty("foo").GetInt32()))
Console.WriteLine("bar = " + JsonSerializer.Serialize(data.GetProperty("bar")))
