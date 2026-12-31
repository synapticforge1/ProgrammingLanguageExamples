// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Existing TypeScript version from this collection (written before the 18-language conversion). ../RESULTS.md compares the languages.
// Math.round() sends a half up: 2.5 gives 3, -2.5 gives -2.
function sciround(value: number, sigfigs: number): number {
    if (value === 0) return 0;
    const sign = value < 0 ? -1 : 1;
    const absValue = Math.abs(value);
    const exponent = Math.floor(Math.log10(absValue) + 1);
    const sigfigp1 = Math.trunc(absValue * Math.pow(10, sigfigs - exponent + 1)) -
                     Math.trunc(absValue * Math.pow(10, sigfigs - exponent)) * 10;
    const sigfig = Math.trunc(absValue * Math.pow(10, sigfigs - exponent)) -
                   Math.trunc(absValue * Math.pow(10, sigfigs - exponent - 1)) * 10;
    const wholenumber = sigfigp1 === 5 && sigfig % 2 === 0
        ? Math.floor(absValue * Math.pow(10, sigfigs - exponent))
        : Math.round(absValue * Math.pow(10, sigfigs - exponent));
    return sign * wholenumber / Math.pow(10, sigfigs - exponent);
}

(function main(): void {
    const digt = 10;
    const numerators = [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    ];
    for (const num of numerators) {
        console.log(sciround(num / 9.0, digt));
        if (num <= 18) {
            console.log(sciround(num / 7.0, digt));
        }
    }
})();