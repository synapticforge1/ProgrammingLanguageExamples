// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to print to stdout (not output.xml) with the task's declaration and 4-space indent. See ATTRIBUTION.md.
using System;
using System.IO;
using System.Text;
using System.Xml;
using System.Xml.Serialization;

Console.OutputEncoding = new UTF8Encoding(false);
var xmlnamespace = new XmlSerializerNamespaces();
xmlnamespace.Add("", ""); //used to stop default namespaces from printing
var sw = new StringWriter();
// the task shows <?xml version="1.0" ?>, which XmlWriter cannot write: omit its declaration and print ours first
var settings = new XmlWriterSettings { OmitXmlDeclaration = true, Indent = true, IndentChars = "    ", NewLineChars = "\n" };
var writer = XmlWriter.Create(sw, settings);
new XmlSerializer(typeof(ExampleXML)).Serialize(writer, new ExampleXML(), xmlnamespace);
writer.Flush();
Console.WriteLine("<?xml version=\"1.0\" ?>");
Console.WriteLine(sw.ToString().Trim());

[XmlRoot("root")]
public class ExampleXML
{
    [XmlElement("element")]
    public string element = "Some text here";
}
