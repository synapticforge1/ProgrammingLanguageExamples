// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: each number prints like Python (a whole number gets ".0", a negative zero prints as -0.0), as main_py.py does; join() printed 1 and 0.
function toReducedRowEchelonForm(M: number[][]): void {
    if (M.length === 0) return;

    let lead = 0;
    const rowCount = M.length;
    const columnCount = M[0].length;

    for (let r = 0; r < rowCount; r++) {
        if (lead >= columnCount) {
            return;
        }
        let i = r;
        while (M[i][lead] === 0) {
            i++;
            if (i === rowCount) {
                i = r;
                lead++;
                if (columnCount === lead) {
                    return;
                }
            }
        }

        // Swap rows
        [M[i], M[r]] = [M[r], M[i]];

        let lv = M[r][lead];
        // Normalize the pivot row
        M[r] = M[r].map(mrx => mrx / lv);

        for (let i = 0; i < rowCount; i++) {
            if (i !== r) {
                lv = M[i][lead];
                // Subtract pivot row from other rows
                M[i] = M[i].map((iv, idx) => iv - lv * M[r][idx]);
            }
        }
        lead++;
    }
}

// Python style: ".0" on whole numbers, "-0.0" for a negative zero
function fmt(x: number): string {
    if (Object.is(x, -0)) return "-0.0";
    return Number.isInteger(x) ? x.toFixed(1) : String(x);
}

// Execution
const mtx: number[][] = [
    [1, 2, -1, -4],
    [2, 3, -1, -11],
    [-2, 0, -3, 22],
];

toReducedRowEchelonForm(mtx);

mtx.forEach(rw => {
    console.log(`[${rw.map(fmt).join(", ")}]`);
});