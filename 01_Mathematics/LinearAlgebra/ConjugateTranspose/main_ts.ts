// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): numbers print as "%g%+gj" (6 significant digits, "-0" for a negative zero), booleans print as True and False, the fields of a matrix are right-aligned to one width, and the second row of the third matrix is (0-0.707107j, 0+0.707107j) as in main_py.py.
// Changed (D92): fields are declared in the class body, because Node only strips types.
// C printf "%g" with 6 significant digits (the values here are never exact ties); plus = always show a sign ("%+g")
function fmtG(x: number, plus: boolean): string {
    const sign = (x < 0 || Object.is(x, -0)) ? "-" : (plus ? "+" : "");
    const a = Math.abs(x);
    if (a === 0) return sign + "0";
    const exp = parseInt(a.toExponential(5).split("e")[1]);
    let body = a.toFixed(Math.max(0, 5 - exp));
    if (body.includes(".")) body = body.replace(/0+$/, "").replace(/\.$/, "");
    return sign + body;
}

const cstr = (c: Complex): string => fmtG(c.re, false) + fmtG(c.im, true) + "j";

class Complex {
    re: number;
    im: number;

    constructor(re: number, im: number) {
        this.re = re;
        this.im = im;
    }

    conjugate(): Complex {
        return new Complex(this.re, -this.im);
    }

    plus(b: Complex): Complex {
        return new Complex(this.re + b.re, this.im + b.im);
    }

    times(b: Complex): Complex {
        return new Complex(
            this.re * b.re - this.im * b.im,
            this.re * b.im + this.im * b.re
        );
    }
}

function conjugateTranspose(m: Complex[][]): Complex[][] {
    const rows = m.length;
    const cols = m[0].length;
    return Array(cols).fill(null).map((_, j) =>
        Array(rows).fill(null).map((_, i) => m[i][j].conjugate())
    );
}

function mmul(ma: Complex[][], mb: Complex[][]): Complex[][] {
    const rowsA = ma.length;
    const colsA = ma[0].length;
    const colsB = mb[0].length;
    return Array(rowsA).fill(null).map((_, i) =>
        Array(colsB).fill(null).map((_, j) =>
            Array(colsA).fill(null).reduce((sum, _, k) =>
                sum.plus(ma[i][k].times(mb[k][j])),
                new Complex(0, 0)
            )
        )
    );
}

function mi(size: number): Complex[][] {
    return Array(size).fill(null).map((_, i) =>
        Array(size).fill(null).map((_, j) =>
            i === j ? new Complex(1, 0) : new Complex(0, 0)
        )
    );
}

function allSame(vector: number[]): boolean {
    return vector.every(v => v === vector[0]);
}

function allNearSame(vector: Complex[], eps: number): boolean {
    return vector.slice(1).every(v =>
        Math.abs(vector[0].re - v.re) < eps && Math.abs(vector[0].im - v.im) < eps
    );
}

function isEqual(matrices: Complex[][][], eps: number): boolean {
    if (!allSame(matrices.map(m => m.length)) ||
        !allSame(matrices.map(m => m[0].length))) {
        return false;
    }
    const rows = matrices[0].length;
    const cols = matrices[0][0].length;
    return Array(rows).fill(null).every((_, i) =>
        Array(cols).fill(null).every((_, j) =>
            allNearSame(matrices.map(m => m[i][j]), eps)
        )
    );
}

function isHermitian(m: Complex[][], ct: Complex[][]): boolean {
    return isEqual([m, ct], 1e-14);
}

function isNormal(m: Complex[][], ct: Complex[][]): boolean {
    return isEqual([mmul(m, ct), mmul(ct, m)], 1e-14);
}

function isUnitary(m: Complex[][], ct: Complex[][]): boolean {
    const mct = mmul(m, ct);
    const ctm = mmul(ct, m);
    const ident = mi(mct.length);
    return isEqual([mct, ctm, ident], 1e-14);
}

function printm(comment: string, m: Complex[][]): void {
    console.log(comment);
    const fields = m.map(row => row.map(cstr));
    const width = Math.max(...fields.flat().map(f => f.length));
    fields.forEach(row => {
        console.log(row.map(f => f.padStart(width)).join(', '));
    });
}

const pyBool = (b: boolean): string => (b ? "True" : "False");

(function main(): void {
    const matrices: Complex[][][] = [
        [
            [new Complex(3, 0), new Complex(2, 1)],
            [new Complex(2, -1), new Complex(1, 0)]
        ],
        [
            [new Complex(1, 0), new Complex(1, 0), new Complex(0, 0)],
            [new Complex(0, 0), new Complex(1, 0), new Complex(1, 0)],
            [new Complex(1, 0), new Complex(0, 0), new Complex(1, 0)]
        ],
        [
            [new Complex(Math.sqrt(2)/2, 0), new Complex(Math.sqrt(2)/2, 0), new Complex(0, 0)],
            [new Complex(0, -Math.sqrt(2)/2), new Complex(0, Math.sqrt(2)/2), new Complex(0, 0)],
            [new Complex(0, 0), new Complex(0, 0), new Complex(0, 1)]
        ]
    ];

    matrices.forEach(matrix => {
        printm("\nMatrix:", matrix);
        const ct = conjugateTranspose(matrix);
        printm("Its conjugate transpose:", ct);
        console.log(`Hermitian? ${pyBool(isHermitian(matrix, ct))}.`);
        console.log(`Normal?    ${pyBool(isNormal(matrix, ct))}.`);
        console.log(`Unitary?   ${pyBool(isUnitary(matrix, ct))}.`);
    });
})();