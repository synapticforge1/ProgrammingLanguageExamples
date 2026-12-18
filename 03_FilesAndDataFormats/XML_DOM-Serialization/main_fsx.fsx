// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Builds the DOM with System.Xml (XmlDocument) and prints the task's declaration itself.
open System
open System.IO
open System.Text
open System.Xml

Console.OutputEncoding <- UTF8Encoding(false)
let doc = XmlDocument()
let root = doc.CreateElement("root")
doc.AppendChild(root) |> ignore
let element = doc.CreateElement("element")
element.AppendChild(doc.CreateTextNode("Some text here")) |> ignore
root.AppendChild(element) |> ignore

let sw = new StringWriter()
let settings = XmlWriterSettings(OmitXmlDeclaration = true, Indent = true, IndentChars = "    ", NewLineChars = "\n")
let writer = XmlWriter.Create(sw, settings)
doc.Save(writer)
writer.Flush()
printfn "<?xml version=\"1.0\" ?>"
printfn "%s" (sw.ToString().Trim())
