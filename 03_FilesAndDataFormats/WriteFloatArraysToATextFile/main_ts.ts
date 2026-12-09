// @ts-ignore
import * as fs from 'node:fs';
// @ts-ignore
import currentModulePaths from 'npm:current-module-paths';

function writedat(
    filename: string,
    x: number[],
    y: number[],
    xprecision: number = 3,
    yprecision: number = 5
): void {
    // Convert to strings first
    const xStrs = x.map(a => a.toPrecision(xprecision));
    const yStrs = y.map(b => b.toPrecision(yprecision));

    // Find maximum widths for alignment
    const maxXWidth = Math.max(...xStrs.map(s => s.length));
    const maxYWidth = Math.max(...yStrs.map(s => s.length));

    // Build aligned lines: right-align x, left-align y (standard for tabular data)
    const data = xStrs.map((xStr, index) => {
        const yStr = yStrs[index];
        return `${xStr.padStart(maxXWidth)}\t${yStr.padEnd(maxYWidth)}`;
    }).join('\n');

    fs.writeFileSync(filename, data);
}

// @ts-ignore
if(import.meta.main) {
    const { __dirname } = currentModulePaths(import.meta.url);

    const x = [1, 2, 3, 1e11];
    const y = x.map(Math.sqrt);
    console.log(y);
    // [1, 1.4142135623730951, 1.7320508075688772, 316227.76601683791]

    writedat(__dirname + '\\sqrt_ts.dat', x, y);

    // check
    const content = fs.readFileSync(__dirname + '\\sqrt_ts.dat', 'utf-8');
    console.log(content);
}