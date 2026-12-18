// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for .NET 10 (System.Web.Script.Serialization is .NET Framework only; System.Text.Json's JsonNode replaces it). See ATTRIBUTION.md.
using System;
using System.Text;
using System.Text.Json.Nodes;

Console.OutputEncoding = new UTF8Encoding(false);

var sample = new JsonObject { ["blue"] = new JsonArray(1, 2), ["ocean"] = "water" };
Console.WriteLine(sample.ToJsonString());

var data = JsonNode.Parse(@"{ ""foo"": 1, ""bar"": [10, ""apples""] }")!;
Console.WriteLine("foo = " + data["foo"]!.GetValue<int>());
Console.WriteLine("bar = " + data["bar"]!.ToJsonString());
