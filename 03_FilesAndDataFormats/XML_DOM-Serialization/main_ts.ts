// @ts-ignore
import { create } from 'npm:xmlbuilder2';

// @ts-ignore
if(import.meta.main) {
  const doc = create({ version: '1.0' })
    .ele('root')
      .ele('element').txt('Some text here').up()
    .up();

  const xml = doc.end({ prettyPrint: true, indent: '    ' });
  console.log(xml);
}