// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text
open System.Xml
open System.Xml.Linq

Console.OutputEncoding <- UTF8Encoding(false)

let characterRemarks =
    [ "April", "Bubbly: I'm > Tam and <= Emily"
      "Tam O'Shanter", "Burns: \"When chapman billies leave the street ...\""
      "Emily", "Short & shrift" ]

let createXml (pairs: (string * string) list) =
    let characters =
        pairs |> List.map (fun (name, remark) -> XElement(XName.Get "Character", remark, XAttribute(XName.Get "name", name)))
    let root = XElement(XName.Get "CharacterRemarks", characters)
    let sb = StringBuilder()
    let settings = XmlWriterSettings(Indent = true, IndentChars = "    ", NewLineChars = "\n", OmitXmlDeclaration = true)
    using (XmlWriter.Create(sb, settings)) (fun writer -> root.WriteTo writer)
    sb.ToString()

Console.WriteLine(createXml characterRemarks)
