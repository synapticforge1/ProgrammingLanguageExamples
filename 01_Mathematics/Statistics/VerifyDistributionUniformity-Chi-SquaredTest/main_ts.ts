// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): a probability below 0 prints as 0.0000: the step sum of the integral comes out slightly too large, which gives -1.5e-08 (printed as -0.0000) for the second data set. Changed: the data set prints as main_py.py prints it.
function GammaInc_Q(a: number, x: number): number {
    const a1 = a - 1;
    const a2 = a - 2;
    const f0 = (t: number): number => Math.pow(t, a1) * Math.exp(-t);
    const df0 = (t: number): number => (a1 - t) * Math.pow(t, a2) * Math.exp(-t);
    
    let y = a1;
    while (f0(y) * (x - y) > 2.0e-8 && y < x) y += 0.3;
    if (y > x) y = x;

    const h = 3.0e-4;
    const n = Math.floor(y / h);
    const hh = 0.5 * h;
    const gamax = h * Array.from({length: n}, (_, j) => n - 1 - j)
        .map(j => h * j)
        .reduce((sum, t) => sum + f0(t) + hh * df0(t), 0);

    return gamax / gamma_spounge(a);
}

let c: number[] | null = null;
function gamma_spounge(z: number): number {
    const a = 12;

    if (c === null) {
        let k1_factrl = 1.0;
        c = [];
        c.push(Math.sqrt(2.0 * Math.PI));
        for (let k = 1; k < a; k++) {
            c.push(Math.exp(a - k) * Math.pow(a - k, k - 0.5) / k1_factrl);
            k1_factrl *= -k;
        }
    }
    
    let accm = c[0];
    for (let k = 1; k < a; k++) {
        accm += c[k] / (z + k);
    }
    accm *= Math.exp(-(z + a)) * Math.pow(z + a, z + 0.5);
    return accm / z;
}

function chi2UniformDistance(dataSet: number[]): number {
    const expected = dataSet.reduce((sum, d) => sum + d, 0) / dataSet.length;
    const cntrd = dataSet.map(d => d - expected);
    return cntrd.reduce((sum, x) => sum + x * x, 0) / expected;
}

function chi2Probability(dof: number, distance: number): number {
    return 1.0 - GammaInc_Q(0.5 * dof, 0.5 * distance);
}

function chi2IsUniform(dataSet: number[], significance: number): boolean {
    const dof = dataSet.length - 1;
    const dist = chi2UniformDistance(dataSet);
    return chi2Probability(dof, dist) > significance;
}

function main() {
    const dset1 = [199809, 200665, 199607, 200270, 199649];
    const dset2 = [522573, 244456, 139979, 71531, 21461];

    for (const ds of [dset1, dset2]) {
        console.log(`Data set: [${ds.join(", ")}]`);
        const dof = ds.length - 1;
        const distance = chi2UniformDistance(ds);
        console.log(`dof: ${dof} distance: ${distance.toFixed(4)}`);
        const prob = chi2Probability(dof, distance);
        console.log(`probability: ${Math.max(0, prob).toFixed(4)}`);
        console.log("uniform? ", chi2IsUniform(ds, 0.05) ? "Yes" : "No");
    }
}

main();

