// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data: attribute name in lower case, and an XmlWriter gives the 4-space indent (XElement.ToString indents by 2). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Xml;
using System.Xml.Linq;

class Program
{
    static string CreateXML(Dictionary<string, string> characterRemarks)
    {
        var remarks = characterRemarks.Select(r => new XElement("Character", r.Value, new XAttribute("name", r.Key)));
        var xml = new XElement("CharacterRemarks", remarks);
        var sb = new StringBuilder();
        var settings = new XmlWriterSettings { Indent = true, IndentChars = "    ", NewLineChars = "\n", OmitXmlDeclaration = true };
        using (var writer = XmlWriter.Create(sb, settings))
        {
            xml.WriteTo(writer);
        }
        return sb.ToString();
    }

    static void Main(string[] args)
    {
        var characterRemarks = new Dictionary<string, string>
        {
            { "April", "Bubbly: I'm > Tam and <= Emily" },
            { "Tam O'Shanter", "Burns: \"When chapman billies leave the street ...\"" },
            { "Emily", "Short & shrift" }
        };

        string xml = CreateXML(characterRemarks);
        Console.WriteLine(xml);
    }
}
