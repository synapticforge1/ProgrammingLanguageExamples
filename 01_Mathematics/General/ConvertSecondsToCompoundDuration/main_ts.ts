// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function duration(seconds: number): string {
    const t: number[] = [];
    const dm: number[] = [60, 60, 24, 7];
    
    for (const divisor of dm) {
        const m = seconds % divisor;
        seconds = Math.floor(seconds / divisor);
        t.push(m);
    }
    t.push(seconds);

    const units = ['wk', 'd', 'hr', 'min', 'sec'];
    return t.reverse()
        .map((num, index) => ({ num, unit: units[index] }))
        .filter(({ num }) => num > 0)
        .map(({ num, unit }) => `${num} ${unit}`)
        .join(', ');
}

(function main() {
    const testSeconds = [7259, 86400, 6000000];
    for (const seconds of testSeconds) {
        console.log(`${seconds.toString().padStart(7)} sec = ${duration(seconds)}`);
    }
})();
