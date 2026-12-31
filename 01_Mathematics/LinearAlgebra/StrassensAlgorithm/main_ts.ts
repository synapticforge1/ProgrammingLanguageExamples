// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: toString joins with ", " and the blank line before the Strassen heading is gone, so the output matches main_py.py.
type Shape = { rows: number; cols: number };

class Matrix {
    data: number[][];

    constructor(data: number[][]) {
        this.data = data;
    }

    get shape(): Shape {
        const cols = this.data.length > 0 ? this.data[0].length : 0;
        return { rows: this.data.length, cols };
    }

    static block(blocks: Matrix[][]): Matrix {
        const newData: number[][] = [];
        for (const hblock of blocks) {
            const innerRows = hblock[0].shape.rows;
            for (let i = 0; i < innerRows; i++) {
                let combinedRow: number[] = [];
                for (const block of hblock) {
                    combinedRow = combinedRow.concat(block.data[i]);
                }
                newData.push(combinedRow);
            }
        }
        return new Matrix(newData);
    }

    dot(b: Matrix): Matrix {
        const { rows: r1, cols: c1 } = this.shape;
        const { cols: c2 } = b.shape;
        const result = Array.from({ length: r1 }, () => Array(c2).fill(0));

        for (let i = 0; i < r1; i++) {
            for (let j = 0; j < c2; j++) {
                for (let k = 0; k < c1; k++) {
                    result[i][j] += this.data[i][k] * b.data[k][j];
                }
            }
        }
        return new Matrix(result);
    }

    add(b: Matrix): Matrix {
        const newData = this.data.map((row, i) => 
            row.map((val, j) => val + b.data[i][j])
        );
        return new Matrix(newData);
    }

    sub(b: Matrix): Matrix {
        const newData = this.data.map((row, i) => 
            row.map((val, j) => val - b.data[i][j])
        );
        return new Matrix(newData);
    }

    strassen(b: Matrix): Matrix {
        const { rows } = this.shape;
        if (rows === 1) return this.dot(b);

        const p = rows / 2;

        const a11 = new Matrix(this.data.slice(0, p).map(r => r.slice(0, p)));
        const a12 = new Matrix(this.data.slice(0, p).map(r => r.slice(p)));
        const a21 = new Matrix(this.data.slice(p).map(r => r.slice(0, p)));
        const a22 = new Matrix(this.data.slice(p).map(r => r.slice(p)));

        const b11 = new Matrix(b.data.slice(0, p).map(r => r.slice(0, p)));
        const b12 = new Matrix(b.data.slice(0, p).map(r => r.slice(p)));
        const b21 = new Matrix(b.data.slice(p).map(r => r.slice(0, p)));
        const b22 = new Matrix(b.data.slice(p).map(r => r.slice(p)));

        const m1 = a11.add(a22).strassen(b11.add(b22));
        const m2 = a21.add(a22).strassen(b11);
        const m3 = a11.strassen(b12.sub(b22));
        const m4 = a22.strassen(b21.sub(b11));
        const m5 = a11.add(a12).strassen(b22);
        const m6 = a21.sub(a11).strassen(b11.add(b12));
        const m7 = a12.sub(a22).strassen(b21.add(b22));

        const c11 = m1.add(m4).sub(m5).add(m7);
        const c12 = m3.add(m5);
        const c21 = m2.add(m4);
        const c22 = m1.sub(m2).add(m3).add(m6);

        return Matrix.block([[c11, c12], [c21, c22]]);
    }

    round(ndigits: number = 0): Matrix {
        const factor = Math.pow(10, ndigits);
        const newData = this.data.map(row => 
            row.map(v => Math.round(v * factor) / factor)
        );
        return new Matrix(newData);
    }

    toString(): string {
        return "[" + this.data.map(row => "[" + row.join(", ") + "]").join(", ") + "]";
    }
}

/**
 * Main function to replicate the Python if __name__ == "__main__": block
 */
(function main() {
    const a = new Matrix([[1, 2], [3, 4]]);
    const b = new Matrix([[5, 6], [7, 8]]);
    const c = new Matrix([
        [1, 1, 1, 1],
        [2, 4, 8, 16],
        [3, 9, 27, 81],
        [4, 16, 64, 256],
    ]);
    const d = new Matrix([
        [4, -3, 4 / 3, -1 / 4],
        [-13 / 3, 19 / 4, -7 / 3, 11 / 24],
        [3 / 2, -2, 7 / 6, -1 / 4],
        [-1 / 6, 1 / 4, -1 / 6, 1 / 24],
    ]);
    const e = new Matrix([
        [1, 2, 3, 4],
        [5, 6, 7, 8],
        [9, 10, 11, 12],
        [13, 14, 15, 16],
    ]);
    const f = new Matrix([
        [1, 0, 0, 0],
        [0, 1, 0, 0],
        [0, 0, 1, 0],
        [0, 0, 0, 1],
    ]);

    console.log("Naive matrix multiplication:");
    console.log(`  a * b = ${a.dot(b).toString()}`);
    console.log(`  c * d = ${c.dot(d).round().toString()}`);
    console.log(`  e * f = ${e.dot(f).toString()}`);

    console.log("Strassen's matrix multiplication:");
    console.log(`  a * b = ${a.strassen(b).toString()}`);
    console.log(`  c * d = ${c.strassen(d).round().toString()}`);
    console.log(`  e * f = ${e.strassen(f).toString()}`);
})();