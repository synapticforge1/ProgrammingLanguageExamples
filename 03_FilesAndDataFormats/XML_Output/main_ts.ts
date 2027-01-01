// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: xmldom leaves > unescaped in text, so it is escaped as &gt; here (the task asks for entity substitution), and lines end with LF instead of CRLF so the output is the same on every platform.
// Changed (D99): @xmldom/xmldom replaces xmldom, which is no longer maintained and has known security problems.
// @ts-ignore
import { DOMImplementation, XMLSerializer } from '@xmldom/xmldom';

function main() {
    const names = ["April", "Tam O'Shanter", "Emily"];

    const remarks = [
        "Bubbly: I'm > Tam and <= Emily",
        "Burns: \"When chapman billies leave the street ...\"",
        "Short & shrift"
    ];

    const domImplementation = new DOMImplementation();
    const doc = domImplementation.createDocument(null, "CharacterRemarks", null);
    const root = doc.documentElement;

    // Create Character elements
    for (let i = 0; i < names.length; i++) {
        const character = doc.createElement("Character");
        character.setAttribute("name", names[i]);
        const remark = doc.createTextNode(remarks[i]);
        character.appendChild(remark);
        root.appendChild(character);
    }

    const serializer = new XMLSerializer();
    const xmlString = serializer.serializeToString(doc)
        .replace(/(<Character [^>]*>)([^<]*)(<\/Character>)/g, (_m: string, a: string, b: string, c: string) => a + b.replace(/>/g, "&gt;") + c);

    // Format XML with indentation
    const formattedXml = formatXml(xmlString);
    console.log(formattedXml);
}

function formatXml(xml: string): string {
    let formatted = '';
    let indent = '';
    const tab = '    '; // 4 spaces for indentation
    xml.split(/>\s*</).forEach(function(node) {
        if (node.match( /^\/\w/ )) {
            indent = indent.substring(tab.length); // Decrease indent
        }
        formatted += indent + '<' + node + '>\n';
        if (node.match( /^<?\w[^>]*[^\/]$/ )) {
            indent += tab; // Increase indent
        }
    });
    return formatted.substring(1, formatted.length-2);
}

main();

