// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for a file-based app: the XML comes from a string (XDocument.Parse) instead of XMLFile1.xml, with the shared test data and UTF-8 stdout. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Text;
using System.Xml.Linq;

Console.OutputEncoding = new UTF8Encoding(false);

string xml = """
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
""";

XDocument xmlDoc = XDocument.Parse(xml);
var query = from p in xmlDoc.Descendants("Student")
            select p.Attribute("Name");

foreach (var item in query)
{
    Console.WriteLine(item.Value);
}
