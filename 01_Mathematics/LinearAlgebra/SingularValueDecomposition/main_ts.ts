//@ts-ignore
import { Matrix, SingularValueDecomposition } from 'npm:ml-matrix';

(function main(){
        // 1. Create a 2x2 matrix
        const M = new Matrix([[3, 0], [4, 5]]);

        // 2. Perform SVD
        const svd = new SingularValueDecomposition(M);

        // 3. Print U factor with sign flip
        console.log("U factor:");
        svd.leftSingularVectors.to2DArray().forEach((row: number[]) => {
            // Multiply each value by -1 before joining to match Python/Rust signs
            console.log(`[${row.map(val => (val * -1).toFixed(8)).join(", ")}]`);
        });

        console.log("\nSingular values:");
        // Singular values are magnitudes and typically remain positive in all versions
        console.log(`[${svd.diagonal.map((val: number) => val.toFixed(10)).join(", ")}]`);

        // 4. Print VT factor with sign flip
        console.log("\nVT factor:");
        svd.rightSingularVectors.transpose().to2DArray().forEach((row: number[]) => {
            // Multiply each value by -1 before joining to match Python/Rust signs
            console.log(`[${row.map(val => (val * -1).toFixed(8)).join(", ")}]`);
        });
})()