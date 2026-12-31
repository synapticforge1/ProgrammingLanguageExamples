// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5, D74): labels and number format follow main_py.py: q:, r:, polyfit:, and each value rounded to 6 decimals in Python repr form (-0.0 as 0.0).
function fmt(x: number): string {
    const s = String(Number(x.toFixed(6)));
    return s.includes(".") ? s : s + ".0";
}

class Matrix {
        rows: number;
        cols: number;
        data: number[][];
    
        constructor(data: number[][]) {
            this.data = data;
            this.rows = data.length;
            this.cols = data[0].length;
        }
    
        static eye(n: number): Matrix {
            const I = new Matrix(Array(n).fill(0).map(() => Array(n).fill(0)));
            for (let i = 0; i < n; i++) {
                I.data[i][i] = 1.0;
            }
            return I;
        }
    
        multiply(B: Matrix): Matrix {
            const C = new Matrix(Array(this.rows).fill(0).map(() => Array(B.cols).fill(0)));
    
            for (let i = 0; i < this.rows; i++) {
                for (let j = 0; j < B.cols; j++) {
                    for (let k = 0; k < this.cols; k++) {
                        C.data[i][j] += this.data[i][k] * B.data[k][j];
                    }
                }
            }
    
            return C;
        }
    
        transpose(): Matrix {
            const T = new Matrix(Array(this.cols).fill(0).map(() => Array(this.rows).fill(0)));
            for (let i = 0; i < this.rows; i++) {
                for (let j = 0; j < this.cols; j++) {
                    T.data[j][i] = this.data[i][j];
                }
            }
            return T;
        }
    
        subtract(B: Matrix): void {
            for (let i = 0; i < this.rows; i++) {
                for (let j = 0; j < this.cols; j++) {
                    this.data[i][j] -= B.data[i][j];
                }
            }
        }
    
        scalarMultiply(scalar: number): void {
            for (let i = 0; i < this.rows; i++) {
                for (let j = 0; j < this.cols; j++) {
                    this.data[i][j] *= scalar;
                }
            }
        }
    
        getSubMatrix(startRow: number, endRow: number, startCol: number, endCol: number): Matrix {
            const subMatrix = new Matrix(Array(endRow - startRow + 1).fill(0).map(() => Array(endCol - startCol + 1).fill(0)));
            for (let i = startRow; i <= endRow; i++) {
                for (let j = startCol; j <= endCol; j++) {
                    subMatrix.data[i - startRow][j - startCol] = this.data[i][j];
                }
            }
            return subMatrix;
        }
    
        setSubMatrix(startRow: number, startCol: number, subMatrix: Matrix): void {
            for (let i = 0; i < subMatrix.rows; i++) {
                for (let j = 0; j < subMatrix.cols; j++) {
                    this.data[startRow + i][startCol + j] = subMatrix.data[i][j];
                }
            }
        }
    
        norm(): number {
            let sum = 0.0;
            for (let i = 0; i < this.rows; i++) {
                for (let j = 0; j < this.cols; j++) {
                    sum += this.data[i][j] * this.data[i][j];
                }
            }
            return Math.sqrt(sum);
        }
    
        print(): void {
            for (let i = 0; i < this.rows; i++) {
                console.log(`[${this.data[i].map(val => fmt(val)).join(" ")}]`);
            }
        }
    }
    
    interface QRResult {
        Q: Matrix;
        R: Matrix;
    }
    
    class QRDecomposition {
        qr(A: Matrix): QRResult {
            const m = A.rows;
            const n = A.cols;
            let Q = Matrix.eye(m);
            let tempA = new Matrix(A.data.map(row => [...row]));
            for (let i = 0; i < n - (m === n ? 1 : 0); i++) {
                const H = Matrix.eye(m);
                const subH = this.makeHouseholder(tempA.getSubMatrix(i, m - 1, i, i));
                H.setSubMatrix(i, i, subH);
                Q = Q.multiply(H);
                tempA = H.multiply(tempA);
            }
            return { Q, R: tempA };
        }
    
        makeHouseholder(a: Matrix): Matrix {
            const m = a.rows;
            const v = new Array(m).fill(0);
            const norm = a.norm();
            const sign = Math.sign(a.data[0][0]);
    
            for (let i = 0; i < m; i++) {
                v[i] = a.data[i][0] / (a.data[0][0] + sign * norm);
            }
            v[0] = 1.0;
    
            const vMatrix = new Matrix([v]);
            const H = Matrix.eye(m);
            const vvT = vMatrix.transpose().multiply(vMatrix);
            const vTv = v.reduce((sum, val) => sum + val * val, 0);
            vvT.scalarMultiply(2.0 / vTv);
            H.subtract(vvT);
    
            return H;
        }
    
        polyfit(x: number[], y: number[], n: number): number[] {
            const m = x.length;
            const A = new Matrix(Array(m).fill(0).map(() => Array(n + 1).fill(0)));
            for (let i = 0; i < m; i++) {
                for (let j = 0; j <= n; j++) {
                    A.data[i][j] = Math.pow(x[i], j);
                }
            }
            const b = new Matrix([y]);
            return this.lsqr(A, b.transpose());
        }
    
        lsqr(a: Matrix, b: Matrix): number[] {
            const qrResult = this.qr(a);
            const q = qrResult.Q;
            const r = qrResult.R;
            const n = r.cols;
            const rSubMatrix = r.getSubMatrix(0, n - 1, 0, n - 1);
            const qTb = q.transpose().multiply(b);
            const qTbSubMatrix = qTb.getSubMatrix(0, n - 1, 0, 0);
            return this.solve(rSubMatrix, qTbSubMatrix);
        }
    
        solve(A: Matrix, b: Matrix): number[] {
            const n = A.rows;
            const x = new Array(n).fill(0);
    
            for (let i = n - 1; i >= 0; i--) {
                let sum = 0.0;
                for (let j = i + 1; j < n; j++) {
                    sum += A.data[i][j] * x[j];
                }
                x[i] = (b.data[i][0] - sum) / A.data[i][i];
            }
    
            return x;
        }
    
        run(): void {
            // Task 1: QR decomposition of the example
            const a = [
                [12.0, -51.0, 4.0],
                [6.0, 167.0, -68.0],
                [-4.0, 24.0, -41.0]
            ];
    
            const A = new Matrix(a);
            const result = this.qr(A);
            console.log("q:");
            result.Q.print();
            console.log("r:");
            result.R.print();
    
            // Task 2: Polynomial regression example
            const x = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
            const y = [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0];
    
            console.log("\npolyfit:");
            const coefficients = this.polyfit(x, y, 2);
            console.log(`[${coefficients.map(coeff => fmt(coeff)).join(" ")}]`);
        }
    }
    
    function main() {
        new QRDecomposition().run();
    }
    
    main();
    
    