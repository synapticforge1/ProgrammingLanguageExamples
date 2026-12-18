// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: reads rsc/test3.xml, and prints the three results in the shared format.
using System;
using System.Collections.Generic;
using System.Text;
using System.Xml;
using System.Xml.XPath;

Console.OutputEncoding = new UTF8Encoding(false);

// Read the xml from the file system.
XmlReader XReader = XmlReader.Create("rsc/test3.xml");

// Create a XPathDocument object (which implements the IXPathNavigable interface)
// which is optimized for XPath operation. (very fast).
IXPathNavigable XDocument = new XPathDocument(XReader);

// Create a Navigator to navigate through the document.
XPathNavigator Nav = XDocument.CreateNavigator();
Nav = Nav.SelectSingleNode("//item");

// Move to the first element of the selection. (if available).
if (Nav.MoveToFirst())
{
  Console.WriteLine("For the first item :  upc = " + Nav.GetAttribute("upc", "") + " and stock = " + Nav.GetAttribute("stock", ""));
}

// Get an iterator to loop over multiple selected nodes.
XPathNodeIterator Iterator = XDocument.CreateNavigator().Select("//price");

Console.Write("\nThe prices of each item are : ");
while (Iterator.MoveNext())
{
  Console.Write(Iterator.Current.Value + "  ");
}
Console.WriteLine();

Iterator = XDocument.CreateNavigator().Select("//name");

// Use a generic list.
List<string> NodesValues = new List<string>();

while (Iterator.MoveNext())
{
  NodesValues.Add(Iterator.Current.Value);
}

Console.WriteLine("\nThe names of each item are as follows :");
foreach (string n in NodesValues.ToArray())
{
  Console.WriteLine("  " + n);
}
