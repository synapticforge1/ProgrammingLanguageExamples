// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: reads rsc/test3.xml instead of the embedded string, and prints the three results in the shared format.
import java.io.File;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.xpath.XPath;
import javax.xml.xpath.XPathConstants;
import javax.xml.xpath.XPathFactory;
import org.w3c.dom.Document;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

public class Main {
	public static void main(String[] args) {
		try {
			Document doc = DocumentBuilderFactory.newInstance()
					.newDocumentBuilder()
					.parse(new File("rsc/test3.xml"));
			XPath xpath = XPathFactory.newInstance().newXPath();
			// 1
			Node item = (Node) xpath.evaluate(
					"/inventory/section/item[1]", doc, XPathConstants.NODE);
			System.out.println("For the first item :  upc = "
					+ item.getAttributes().getNamedItem("upc").getTextContent()
					+ " and stock = "
					+ item.getAttributes().getNamedItem("stock").getTextContent());
			// 2
			NodeList nodes = (NodeList) xpath.evaluate(
					"/inventory/section/item/price", doc,
					XPathConstants.NODESET);
			System.out.print("\nThe prices of each item are : ");
			for (int i = 0; i < nodes.getLength(); i++)
				System.out.print(nodes.item(i).getTextContent() + "  ");
			System.out.println();
			// 3
			NodeList names = (NodeList) xpath.evaluate(
					"/inventory/section/item/name", doc,
					XPathConstants.NODESET);
			System.out.println("\nThe names of each item are as follows :");
			for (int i = 0; i < names.getLength(); i++)
				System.out.println("  " + names.item(i).getTextContent());
		} catch (Exception e) {
			System.out.println("Error ocurred while parsing XML.");
		}
	}
}
