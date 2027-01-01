// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// Changed (D99): @xmldom/xmldom replaces xmldom, which is no longer maintained and has known security problems.
// @ts-ignore
import { DOMParser } from '@xmldom/xmldom';

const xml = `
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
`;

const parser = new DOMParser();
const doc = parser.parseFromString(xml, 'text/xml');
const nList = doc.getElementsByTagName('Student');
    
for (let i = 0; i < nList.length; i++) {
    const node = nList.item(i);
    if (node.nodeType === 1) { // 1 is ELEMENT_NODE
        // deno-lint-ignore no-explicit-any
        const element = node as any;
        const name = element.getAttribute('Name');
        console.log(name);
    }
}