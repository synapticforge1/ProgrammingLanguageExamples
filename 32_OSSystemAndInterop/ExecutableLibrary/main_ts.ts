// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Written for this collection from the task description and the folder's old hailstone_lib.ts (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Replaces the Ackermann C code that stood in main_ts.ts (D17).
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
// ---- the library ----
function hailstone(n: number): number[] {
    const seq: number[] = [n];
    while (n > 1) {
        n = n & 1 ? 3 * n + 1 : Math.floor(n / 2);
        seq.push(n);
    }
    return seq;
}

const list = (a: number[]) => "[" + a.join(", ") + "]";

// The library's own demo.
function libraryMain(): void {
    const h = hailstone(27);
    console.log(`hailstone(27) has ${h.length} elements, starts with ${list(h.slice(0, 4))} and ends with ${list(h.slice(-4))}.`);

    let maxLength = 0;
    let maxNumber = 0;
    for (let i = 1; i < 100000; i++) {
        const length = hailstone(i).length;
        if (length > maxLength) {
            maxLength = length;
            maxNumber = i;
        }
    }
    console.log(`Maximum length ${maxLength} was found for hailstone(${maxNumber}) for numbers <100,000`);
}

// ---- the client ----
libraryMain();

const upto = 100000;
const freq = new Map<number, number>();
for (let n = 1; n < upto; n++) {
    const len = hailstone(n).length;
    freq.set(len, (freq.get(len) ?? 0) + 1);
}
let bestLen = 0;
let best = 0;
for (const [len, count] of freq) {
    if (count > best) {
        best = count;
        bestLen = len;
    }
}
console.log(`The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<${upto}, is ${bestLen}. It occurs ${best} times.`);
