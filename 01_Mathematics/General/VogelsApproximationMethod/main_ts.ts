// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const supply: number[] = [50, 60, 50, 50];
const demand: number[] = [30, 20, 70, 30, 60];

const costs: number[][] = [
    [16, 16, 13, 22, 17],
    [14, 14, 13, 19, 15],
    [19, 19, 20, 23, 50],
    [50, 12, 50, 15, 11]
];

const nRows: number = supply.length;
const nCols: number = demand.length;

const rowDone: boolean[] = new Array(nRows).fill(false);
const colDone: boolean[] = new Array(nCols).fill(false);
const results: number[][] = Array.from({ length: nRows }, () => new Array(nCols).fill(0));

function nextCell(): number[] {
    const res1 = maxPenalty(nRows, nCols, true);
    const res2 = maxPenalty(nCols, nRows, false);
    if (res1[3] === res2[3]) 
        return res1[2] < res2[2] ? res1 : res2;
    return res1[3] > res2[3] ? res2 : res1;
}
 
function diff(j: number, len: number, isRow: boolean): number[] {
    let min1 = Number.MAX_SAFE_INTEGER;
    let min2 = min1;
    let minP = -1;
    for (let i = 0; i < len; i++) {
        const done = isRow ? colDone[i] : rowDone[i];
        if (done) continue;
        const c = isRow ? costs[j][i] : costs[i][j];
        if (c < min1) {
            min2 = min1;
            min1 = c;
            minP = i;
        }
        else if (c < min2) min2 = c;
    }
    return [min2 - min1, min1, minP];
}

function maxPenalty(len1: number, len2: number, isRow: boolean): number[] {
    let md = Number.MIN_SAFE_INTEGER;
    let pc = -1;
    let pm = -1;
    let mc = -1;
    for (let i = 0; i < len1; i++) {
        const done = isRow ? rowDone[i] : colDone[i];
        if (done) continue;
        const res = diff(i, len2, isRow);
        if (res[0] > md) {
            md = res[0];  // max diff
            pm = i;       // pos of max diff
            mc = res[1];  // min cost
            pc = res[2];  // pos of min cost
        }
    }
    return isRow ? [pm, pc, mc, md] : [pc, pm, mc, md];
}
         
function main() {
    let supplyLeft = supply.reduce((a, b) => a + b, 0);
    let totalCost = 0;
    while (supplyLeft > 0) {
        const cell = nextCell();
        const r = cell[0];
        const c = cell[1];
        const q = Math.min(demand[c], supply[r]);
        demand[c] -= q;
        if (demand[c] === 0) colDone[c] = true;
        supply[r] -= q;
        if (supply[r] === 0) rowDone[r] = true;
        results[r][c] = q;
        supplyLeft -= q;
        totalCost += q * costs[r][c];
    }

    console.log("    A   B   C   D   E");
    for (let i = 0; i < results.length; i++) {
        const result = results[i];
        process.stdout.write(String.fromCharCode('W'.charCodeAt(0) + i));
        for (const item of result) {
            process.stdout.write(`  ${item.toString().padStart(2)}`);
        }
        console.log();
    }
    console.log(`\nTotal Cost = ${totalCost}`);
}

main();

