(function main() {
    let oldPhi: number = 1.0;
    let phi: number = 1.0;
    let iters: number = 0;
    const limit: number = 1e-5;
    while (true) {
        phi = 1.0 + 1.0 / oldPhi;
        iters++;
        if (Math.abs(phi - oldPhi) <= limit) break;
        oldPhi = phi;
    }

    console.log(`Final value of phi : ${phi}`);
    const actualPhi: number = (1.0 + Math.sqrt(5.0)) / 2.0;
    console.log(`Number of iterations : ${iters}`);
    console.log(`Error (approx) : ${(phi - actualPhi).toExponential()}`);
})();