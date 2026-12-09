// @ts-ignore: module
import { abs } from 'npm:mathjs';

function main() {
    const height = [1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63,
        1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83];
    const weight = [52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93,
        61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46];

    const X = height.map(h => [1.0, h, h * h]);
    const y = weight.map(w => [w]);

    const XT = transpose(X);
    const XTX = matrixMultiply(XT, X);
    const XTXInv = inverse(XTX);
    const XTXInvXT = matrixMultiply(XTXInv, XT);
    const result = matrixMultiply(XTXInvXT, y);

    console.log(result.flat());
}

function transpose(matrix: number[][]): number[][] {
    return matrix[0].map((_, i) => matrix.map(row => row[i]));
}

function matrixMultiply(a: number[][], b: number[][]): number[][] {
    const result: number[][] = Array(a.length).fill(0).map(() => Array(b[0].length).fill(0));
    for (let i = 0; i < a.length; i++) {
        for (let j = 0; j < b[0].length; j++) {
            for (let k = 0; k < b.length; k++) {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }
    return result;
}

function inverse(matrix: number[][]): number[][] {
    const n = matrix.length;
    const augmentedMatrix: number[][] = matrix.map(row => [...row, ...Array(n).fill(0)]);
    for (let i = 0; i < n; i++) {
        augmentedMatrix[i][n + i] = 1;
    }

    for (let i = 0; i < n; i++) {
        let maxElement = abs(augmentedMatrix[i][i]);
        let maxRow = i;
        for (let k = i + 1; k < n; k++) {
            if (abs(augmentedMatrix[k][i]) > maxElement) {
                maxElement = abs(augmentedMatrix[k][i]);
                maxRow = k;
            }
        }

        [augmentedMatrix[i], augmentedMatrix[maxRow]] = [augmentedMatrix[maxRow], augmentedMatrix[i]];

        for (let k = i + 1; k < n; k++) {
            const factor = augmentedMatrix[k][i] / augmentedMatrix[i][i];
            for (let j = i; j < 2 * n; j++) {
                augmentedMatrix[k][j] -= factor * augmentedMatrix[i][j];
            }
        }
    }

    for (let i = n - 1; i >= 0; i--) {
        for (let j = i - 1; j >= 0; j--) {
            const factor = augmentedMatrix[j][i] / augmentedMatrix[i][i];
            for (let k = 2 * n - 1; k >= i; k--) {
                augmentedMatrix[j][k] -= factor * augmentedMatrix[i][k];
            }
        }
        const divisor = augmentedMatrix[i][i];
        for (let j = 2 * n - 1; j >= i; j--) {
            augmentedMatrix[i][j] /= divisor;
        }
    }

    return augmentedMatrix.map(row => row.slice(n));
}

main();

