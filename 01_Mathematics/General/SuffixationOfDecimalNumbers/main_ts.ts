// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: replaceAll removes every comma (replace removed only the first, so 87,654,321 gave 87.654K); an omitted argument prints as None, as main_py does.
function suffize(num: string, digits?: number, base: number = 10): string {
        const suffixes = ['', 'K', 'M', 'G', 'T', 'P', 'E', 'Z', 'Y', 'X', 'W', 'V', 'U', 'googol'];

        const exponentDistance = base === 2 ? 10 : 3;
        num = num.trim().replaceAll(',', '');
        const numSign = num[0] === '+' || num[0] === '-' ? num[0] : '';

        let numValue = Math.abs(parseFloat(num));

        let suffixIndex = 0;
        if (base === 10 && numValue >= 1e100) {
            suffixIndex = 13;
            numValue /= 1e100;
        } else if (numValue > 1) {
            const magnitude = Math.floor(Math.log(numValue) / Math.log(base));
            suffixIndex = Math.min(Math.floor(magnitude / exponentDistance), 12);
            numValue /= Math.pow(base, exponentDistance * suffixIndex);
        }

        let numStr: string;
        if (digits !== undefined) {
            numStr = numValue.toFixed(digits);
        } else {
            numStr = numValue.toFixed(3).replace(/\.?0+$/, '');
        }

        return numSign + numStr + suffixes[suffixIndex] + (base === 2 ? 'i' : '');
}

(function main() {
        const tests: [string, number?, number?][] = [
            ['87,654,321'],
            ['-998,877,665,544,332,211,000', 3],
            ['+112,233', 0],
            ['16,777,216', 1],
            ['456,789,100,000,000', 2],
            ['456,789,100,000,000', 2, 10],
            ['456,789,100,000,000', 5, 2],
            ['456,789,100,000.000e+00', 0, 10],
            ['+16777216', undefined, 2],
            ['1.2e101']
        ];

        for (const test of tests) {
            console.log(test.map(x => x === undefined ? 'None' : String(x)).join(' ') + ' : ' + suffize(...test));
        }
})()    