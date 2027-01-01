// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): every value is rounded to 14 significant digits (fmt), because the last digits depend on the math library. Changed: the output follows main_py.py (the standard, D5), with the same second (3 x 2) matrix, and the sign flip of the old file (multiply by -1) is replaced by one convention that every language shares: singular values descending, the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).
//@ts-ignore
import { Matrix, SingularValueDecomposition } from 'npm:ml-matrix@6.15.1';

// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
        const s = String(Number(x.toPrecision(14)));
        return /[.e]/.test(s) ? s : s + '.0';
}

function rowText(r: number[]): string {
        return '[' + r.map(fmt).join(', ') + ']';
}

(function main(){
        const data = [
                [[3, 0], [4, 5]],
                [[1, 2], [4, 5], [5, 3]],
        ];
        data.forEach((a: number[][], idx: number) => {
                const m = a.length, n = a[0].length;
                // 1. Create the matrix
                const M = new Matrix(a);

                // 2. Perform SVD (the library sorts the singular values in descending order)
                const svd = new SingularValueDecomposition(M);
                const U: number[][] = svd.leftSingularVectors.to2DArray();
                const S: number[] = Array.from(svd.diagonal as number[]);
                const V: number[][] = svd.rightSingularVectors.to2DArray();

                // 3. Sign convention: the first component of each U column larger than 1e-9 in size is positive
                for (let k = 0; k < S.length; k++) {
                        const first = U.map(r => r[k]).find(x => Math.abs(x) > 1e-9) ?? 0;
                        if (first < 0) {
                                U.forEach(r => { r[k] = -r[k]; });
                                V.forEach(r => { r[k] = -r[k]; });
                        }
                }
                const VT = V[0].map((_, j) => V.map(r => r[j]));

                if (idx > 0) console.log();
                console.log(`A (${m} x ${n}):`);
                a.forEach(r => console.log(rowText(r)));
                console.log("\nU Factor:");
                U.forEach(r => console.log(rowText(r)));
                console.log("\nSingular Values:");
                console.log(rowText(S));
                console.log("\nVT Factor:");
                VT.forEach(r => console.log(rowText(r)));

                let err = 0;
                for (let i = 0; i < m; i++) for (let j = 0; j < n; j++) {
                        let sum = 0;
                        for (let k = 0; k < S.length; k++) sum += U[i][k] * S[k] * VT[k][j];
                        err = Math.max(err, Math.abs(sum - a[i][j]));
                }
                console.log("\nU * Sigma * VT reproduces A: " + (err < 1e-12 ? "yes" : "no"));
        });
})()
