class Complex {
    constructor(public re: number, public im: number) {}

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
    const width = Math.max(...m.flat().map(c => `${c.re.toFixed(3)}${c.im >= 0 ? '+' : ''}${c.im.toFixed(3)}j`.length));
    m.forEach(row => {
        console.log(row.map(c => `${c.re.toFixed(3)}${c.im >= 0 ? '+' : ''}${c.im.toFixed(3)}j`.padStart(width)).join(', '));
    });
}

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
            [new Complex(0, Math.sqrt(2)/2), new Complex(0, -Math.sqrt(2)/2), new Complex(0, 0)],
            [new Complex(0, 0), new Complex(0, 0), new Complex(0, 1)]
        ]
    ];

    matrices.forEach(matrix => {
        printm("\nMatrix:", matrix);
        const ct = conjugateTranspose(matrix);
        printm("Its conjugate transpose:", ct);
        console.log(`Hermitian? ${isHermitian(matrix, ct)}.`);
        console.log(`Normal?    ${isNormal(matrix, ct)}.`);
        console.log(`Unitary?   ${isUnitary(matrix, ct)}.`);
    });
})();