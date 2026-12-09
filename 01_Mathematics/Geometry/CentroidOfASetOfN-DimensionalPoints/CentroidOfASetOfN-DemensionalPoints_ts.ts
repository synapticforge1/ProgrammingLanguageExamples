#!bun run --bun
function centroid(pts: number[][]): void {
        const n = pts.length;
        const d = pts[0].length;
        const ctr: number[] = new Array(d).fill(0.0);
    
        for (let j = 0; j < d; ++j) {
            for (let i = 0; i < n; ++i) {
                ctr[j] += pts[i][j];
            }
            ctr[j] /= n;
        }
    
        console.log(JSON.stringify(pts) + " => Centroid: " + JSON.stringify(ctr));
}
    
const pts1: number[][] = [[1], [2], [3]];
const pts2: number[][] = [[8, 2], [0, 0]];
const pts3: number[][] = [[5, 5, 0], [10, 10, 0]];
const pts4: number[][] = [[1, 3.1, 6.5], [-2, -5, 3.4], [-7, -4, 9], [2, 0, 3]];
const pts5: number[][] = [[0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0]];
    
centroid(pts1);
centroid(pts2);
centroid(pts3);
centroid(pts4);
centroid(pts5);    