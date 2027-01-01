// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import process from "node:process";

const STX = '\u0002';
const ETX = '\u0003';

function compareStrings(a: string, b: string): number {
    return (a > b ? 1 : 0) - (a < b ? 1 : 0);
}

function bwt(s: string): string {
    if (s.includes(STX) || s.includes(ETX)) {
        throw new Error("String can't contain STX or ETX");
    }
    const ss = STX + s + ETX;
    const table = Array.from({ length: ss.length }, (_, i) => ss.slice(i) + ss.slice(0, i));
    table.sort((a, b) => compareStrings(a, b));
    return table.map(row => row[row.length - 1]).join('');
}

function ibwt(r: string): string {
    const lenR = r.length;
    let table: string[] = Array(lenR).fill('');
    for (let i = 0; i < lenR; i++) {
        table = table.map((_, j) => r[j] + table[j]).sort((a, b) => compareStrings(a, b));
    }
    const result = table.find(row => row[row.length - 1] === ETX);
    return result ? result.slice(1, -1) : '';
}

function makePrintable(s: string): string {
    return s.replace(new RegExp(STX, 'g'), '^').replace(new RegExp(ETX, 'g'), '|');
}

(function main(): void {
    const tests = [
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\u0002ABC\u0003"
    ];
    
    for (const test of tests) {
        const t = makePrintable(test);
        console.log(t);
        process.stdout.write(" --> ");
        try {
            const r = bwt(test);
            const t = makePrintable(r);
            console.log(t);
            const s = ibwt(r);
            const t2 = makePrintable(s);
            console.log(" -->", t2, "\n");
        } catch (e) {
            if (e instanceof Error) {
                console.log(e.message);
            }
        }
    }
})()