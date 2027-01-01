// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { parse } from 'npm:csv-parse@7.0.3/sync';
// @ts-ignore
import { create } from 'npm:xmlbuilder2@5.1.5';

function csv2html_robust(txt: string, header: boolean = true, attr: Record<string, Record<string, string>> = {}): string {
    const records = parse(txt, { 
        columns: true, 
        skip_empty_lines: true,
        trim: true
    });

    const doc = create({ version: '1.0', encoding: 'UTF-8' });
    const table = doc.ele('TABLE', attr['TABLE'] || {});
    const thead = table.ele('THEAD', attr['THEAD'] || {});
    const thead_tr = thead.ele('TR');
    const tbody = table.ele('TBODY', attr['TBODY'] || {});

    if (header && records.length > 0) {
        Object.keys(records[0]).forEach(name => {
            thead_tr.ele("TH").txt(name);
        });
    }

    // @ts-ignore
    records.forEach(row => {
        const tr_elem = tbody.ele('TR', attr['TR'] || {});

        Object.keys(row).forEach(field => {
            tr_elem.ele('TD', attr['TD'] || {}).txt(row[field]);
        });
    });

    return doc.end({ prettyPrint: true, headless: true });
}

(function main() {
    const csvtxt = `
Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!
    `;

    const htmltxt = csv2html_robust(csvtxt, true, {
        'TABLE': { 'border': "1", 'summary': "csv2html extra program output" },
        'THEAD': { 'bgcolor': "yellow" },
        'TBODY': { 'bgcolor': "orange" }
    });

    console.log(htmltxt);
})()