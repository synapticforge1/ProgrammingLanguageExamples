function centroid(pts: number[][]): void {
    const n = pts.length;
    const d = pts[0].length;
    const ctr = new Array(d).fill(0);

    for (let j = 0; j < d; j++) {
        for (let i = 0; i < n; i++) {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n;
    }

    console.log(`{${pts.map(point => `{${point.join(',')}}`).join(',')}} => Centroid: {${ctr.join(',')}}`);
}

if (import.meta.main) {
    const pts1 = [[1.0], [2.0], [3.0]];
    const pts2 = [[8.0, 2.0], [0.0, 0.0]];
    const pts3 = [[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]];
    const pts4 = [[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]];
    const pts5 = [[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]];

    centroid(pts1);
    centroid(pts2);
    centroid(pts3);
    centroid(pts4);
    centroid(pts5);
}