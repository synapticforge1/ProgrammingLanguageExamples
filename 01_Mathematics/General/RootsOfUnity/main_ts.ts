// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a bracketed list that starts with the integer 1. Changed (D74): each value is rounded to 14 significant digits (fmt), because the last digits depend on the platform's math library.
// Changed (D92): fields are declared in the class body, because Node only strips types.
// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
        const s = String(Number(x.toPrecision(14)));
        return /[.e]/.test(s) ? s : s + '.0';
}

class Complex {
        r: number;
        i: number;

        constructor(r: number, i: number) {
            this.r = r;
            this.i = i;
        }
    
        toString(): string {
            if (this.i === 0) return fmt(this.r);
            if (this.r === 0) return fmt(this.i) + 'i';
            return `${fmt(this.r)} + ${fmt(this.i)}i`;
        }
}
    
function unityRoots(n: number): Complex[] {
        return Array.from({ length: n - 1 }, (_, i) => {
            const a = (i + 1) * 2 * Math.PI / n;
            let r = Math.cos(a);
            let im = Math.sin(a);
            r = Math.abs(r) < 1e-6 ? 0 : r;
            im = Math.abs(im) < 1e-6 ? 0 : im;
            return new Complex(r, im);
        });
}
    
(function main(): void {
        for (let i = 1; i <= 4; i++) {
            console.log('[' + ['1', ...unityRoots(i).map(x => x.toString())].join(', ') + ']');
        }
        console.log('[' + ['1', ...unityRoots(5).map(x => x.toString())].join(', ') + ']');
})()
