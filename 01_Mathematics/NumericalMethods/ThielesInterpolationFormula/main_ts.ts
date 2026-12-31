// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): prints 10 decimals instead of 15: reciprocal differences magnify rounding, so one last-bit difference between math libraries can change the later ones.
function thieleInterpolator(x: number[], y: number[]): (xin: number) => number {
    const ρ: number[][] = y.map((yi, i) => Array(y.length - i).fill(yi));
    
    for (let i = 0; i < ρ.length - 1; i++) {
        ρ[i][1] = (x[i] - x[i + 1]) / (ρ[i][0] - ρ[i + 1][0]);
    }
    
    for (let i = 2; i < ρ.length; i++) {
        for (let j = 0; j < ρ.length - i; j++) {
            ρ[j][i] = (x[j] - x[j + i]) / (ρ[j][i - 1] - ρ[j + 1][i - 1]) + ρ[j + 1][i - 2];
        }
    }
    
    const ρ0 = ρ[0];
    
    return function interpolate(xin: number): number {
        let a = 0;
        for (let i = ρ0.length - 1; i > 1; i--) {
            a = (xin - x[i - 1]) / (ρ0[i] - ρ0[i - 2] + a);
        }
        return y[0] + (xin - x[0]) / (ρ0[1] + a);
    };
}

(function main(): void {
    // task 1: build 32 row trig table
    const xVal: number[] = Array.from({length: 32}, (_, i) => i * 0.05);
    const tSin: number[] = xVal.map(x => Math.sin(x));
    const tCos: number[] = xVal.map(x => Math.cos(x));
    const tTan: number[] = xVal.map(x => Math.tan(x));

    // task 2: define inverses
    const iSin = thieleInterpolator(tSin, xVal);
    const iCos = thieleInterpolator(tCos, xVal);
    const iTan = thieleInterpolator(tTan, xVal);

    // task 3: demonstrate identities
    console.log((6 * iSin(0.5)).toFixed(10));
    console.log((3 * iCos(0.5)).toFixed(10));
    console.log((4 * iTan(1.0)).toFixed(10));
})()