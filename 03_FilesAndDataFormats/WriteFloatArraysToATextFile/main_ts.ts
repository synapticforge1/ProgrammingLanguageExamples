// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_ts/ folder (removed at the end, retrying because Windows can briefly hold a deleted file) and prints only the file's lines, relative to it.
// Changed: writes the task's format (%.3g, a tab, %.5g, no column padding: toPrecision keeps trailing zeros, so formatG builds the %g form), no longer prints the y list, and uses the current folder instead of npm:current-module-paths.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
import * as fs from 'node:fs';

// Windows can briefly hold a deleted file, so removal retries.
async function removeWork(work: string) {
    for (let i = 0; i < 50; i++) {
        try { fs.rmSync(work, { recursive: true, force: true }); } catch (_e) { }
        if (!fs.existsSync(work)) return;
        await new Promise((r) => setTimeout(r, 20));
    }
    throw new Error("cannot remove " + work);
}

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
function formatG(v: number, prec: number): string {
    const [mant, exps] = v.toExponential(prec - 1).split('e');
    const exp = parseInt(exps, 10);
    const strip = (s: string) => s.includes('.') ? s.replace(/0+$/, '').replace(/\.$/, '') : s;
    if (exp < -4 || exp >= prec) {
        const a = Math.abs(exp);
        return strip(mant) + 'e' + (exp < 0 ? '-' : '+') + (a < 10 ? '0' : '') + a;
    }
    return strip(v.toFixed(prec - 1 - exp));
}

function writedat(
    filename: string,
    x: number[],
    y: number[],
    xprecision: number = 3,
    yprecision: number = 5
): void {
    const data = x.map((a, index) =>
        `${formatG(a, xprecision)}\t${formatG(y[index], yprecision)}\n`
    ).join('');

    fs.writeFileSync(filename, data);
}

async function main() {
    const work = "work_ts";
    await removeWork(work);
    fs.mkdirSync(work, { recursive: true });
    const path = work + "/sqrt.dat";

    const x = [1, 2, 3, 1e11];
    const y = x.map(Math.sqrt);

    writedat(path, x, y);

    // check
    const content = fs.readFileSync(path, 'utf-8');
    console.log(content.replace(/\n$/, ''));

    await removeWork(work);
}

main();
