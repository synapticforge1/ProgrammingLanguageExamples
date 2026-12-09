#! deno run
function compareStrings(a: string, b: string): number {
    return a.localeCompare(b);
}

const STX = '\u0002', ETX = '\u0003';

function bwt(s: string): string | null {
    if (s.includes(STX) || s.includes(ETX)) return null;
    const ss = STX + s + ETX;
    const len = ss.length;
    let table: string[] = [];

    for (let i = 0; i < len; ++i) {
        table.push(ss.slice(i) + ss.slice(0, i));
    }

    table.sort(compareStrings);

    return table.map(row => row[len - 1]).join('');
}

function ibwt(r: string): string {
    const len = r.length;
    let table: string[] = new Array(len).fill('');

    for (let i = 0; i < len; ++i) {
        for (let j = 0; j < len; ++j) {
            table[j] = r[j] + table[j];
        }
        table.sort(compareStrings);
    }

    for (let row of table) {
        if (row.endsWith(ETX)) {
            return row.slice(1, -1);
        }
    }

    return '';
}

function makePrintable(s: string): string {
    return s.replace(new RegExp(STX, 'g'), '^').replace(new RegExp(ETX, 'g'), '|');
}

function main() {
    const tests: string[] = [
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\u0002ABC\u0003"
    ];

    for (let test of tests) {
        const t = makePrintable(test);
        console.log(t);
        console.log(" --> ");
        const res = bwt(test);
        if (res === null) {
            console.log("ERROR: String can't contain STX or ETX");
        } else {
            const printableRes = makePrintable(res);
            console.log(printableRes);
            const s = ibwt(res);
            const printableS = makePrintable(s);
            console.log(" --> " + printableS + "\n");
        }
    }
}

main();


