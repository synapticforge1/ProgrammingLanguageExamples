// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints the declaration as <?xml version="1.0" ?> as the task shows it.
// @ts-ignore
import { create } from 'npm:xmlbuilder2@5.1.5';

// @ts-ignore
if(import.meta.main) {
  const doc = create({ version: '1.0' })
    .ele('root')
      .ele('element').txt('Some text here').up()
    .up();

  const xml = doc.end({ prettyPrint: true, indent: '    ' });
  console.log(xml.replace(/^<\?xml version="1.0"\?>/, '<?xml version="1.0" ?>'));
}