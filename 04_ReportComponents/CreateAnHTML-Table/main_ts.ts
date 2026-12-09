// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The random numbers are replaced by one fixed table so the output is deterministic.
const FIXED: number[] = [4821, 7305, 1962, 9140, 2577, 6038, 3316, 8891, 5724,
    7059, 1483, 9276, 2648, 6512, 3897];
let next = 0;
function rand9999(): number {
        return FIXED[next++];
    }
    
    function tag(attr: string = '', kwargs: { [key: string]: string }): string {
        for (const [tag, txt] of Object.entries(kwargs)) {
            return `<${tag}${attr}>${txt}</${tag}>`;
        }
        return '';
    }
    
    (function main(): void {
        const header = tag('', { tr: ',X,Y,Z'.split(',').map(txt => tag('', { th: txt })).join('') }) + '\n';
        const rows = Array.from({ length: 5 }, (_, i) => 
            tag('', { tr: tag(' style="font-weight: bold;"', { td: (i + 1).toString() }) +
                Array.from({ length: 3 }, () => tag('', { td: rand9999().toString() })).join('')
            })
        ).join('\n');
        const table = tag('', { table: '\n' + header + rows + '\n' });
        console.log(table);
    })()  