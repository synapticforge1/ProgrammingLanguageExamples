#! bun run --bun
class CholeskyProgram {
    public static main(): void {
        const test1: number[][] = [
            [25, 15, -5],
            [15, 18, 0],
            [-5, 0, 11],
        ];
        const test2: number[][] = [
            [18, 22, 54, 42],
            [22, 70, 86, 62],
            [54, 86, 174, 134],
            [42, 62, 134, 106],
        ];
        const chol1: number[][] = CholeskyProgram.cholesky(test1);
        const chol2: number[][] = CholeskyProgram.cholesky(test2);
        console.log("Test 1: ");
        CholeskyProgram.print(test1);
        console.log("");
        console.log("Lower Cholesky 1: ");
        CholeskyProgram.print(chol1);
        console.log("");
        console.log("Test 2: ");
        CholeskyProgram.print(test2);
        console.log("");
        console.log("Lower Cholesky 2: ");
        CholeskyProgram.print(chol2);
    }

    public static print(a: number[][]): void {
        const n: number = a.length;
        let sb: string = "";
        for (let r = 0; r < n; r++) {
            let s: string = "";
            for (let c = 0; c < n; c++) {
                s += a[r][c].toFixed(5).padStart(9) + ",";
            }
            sb += s + "\n";
        }
        console.log(sb);
    }

    public static cholesky(a: number[][]): number[][] {
        const n: number = a.length;
        const ret: number[][] = Array.from({ length: n }, () => new Array(n).fill(0));
        for (let r = 0; r < n; r++) {
            for (let c = 0; c <= r; c++) {
                if (c === r) {
                    let sum: number = 0;
                    for (let j = 0; j < c; j++) {
                        sum += ret[c][j] * ret[c][j];
                    }
                    ret[c][c] = Math.sqrt(a[c][c] - sum);
                } else {
                    let sum: number = 0;
                    for (let j = 0; j < c; j++) {
                        sum += ret[r][j] * ret[c][j];
                    }
                    ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum);
                }
            }
        }
        return ret;
    }
}

// To run the main method
CholeskyProgram.main();