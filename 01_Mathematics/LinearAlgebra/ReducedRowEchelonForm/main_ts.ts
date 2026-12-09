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

// Execution
const mtx: number[][] = [
    [1, 2, -1, -4],
    [2, 3, -1, -11],
    [-2, 0, -3, 22],
];

toReducedRowEchelonForm(mtx);

mtx.forEach(rw => {
    console.log(`[${rw.join(", ")}]`);
});