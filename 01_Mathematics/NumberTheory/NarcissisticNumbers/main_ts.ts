// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the loop runs over lengths 1 to 8 like main_py.py (the standard, D5); it also ran a length 0 and printed an extra empty "length 0:" line.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// Changed (D92): fields are declared in the class body, because Node only strips types.
class Narcissistics {
    private power: number[] = new Array(10).fill(0);
    private dsum: number[];
    max_len: number;

    constructor(max_len: number) { this.max_len = max_len; this.dsum = new Array(max_len + 1); }
    private count: number[] = new Array(10).fill(0);
    private len: number = 0;
    private ord0: number = '0'.charCodeAt(0);
    private results: number[] = []; // Array to accumulate found narcissistic numbers

    private check_perm() {
        let out = new Array(10).fill(0);
        const s = this.dsum[0].toString();
        for (const d of s) {
            const c = d.charCodeAt(0) - this.ord0;
            out[c] += 1;
            if (out[c] > this.count[c]) {
                return;
            }
        }
        if (s.length === this.len) {
            // Accumulate valid narcissistic number instead of printing immediately.
            this.results.push(this.dsum[0]);
        }
    }

    private narc2(pos: number, d: number): void {
        if (pos === 0) {
            this.check_perm();
            return;
        }

        while (true) {
            this.dsum[pos - 1] = this.dsum[pos] + this.power[d];
            this.count[d]++;
            this.narc2(pos - 1, d);
            this.count[d] -= 1;
            if (d === 0) {
                break;
            }
            d -= 1;
        }
    }

    show(n: number): void {
        this.len = n;
        // Clear previous results for each call
        this.results = [];
        for (const i in this.power) {
            this.power[i] = Math.pow(Number(i), n);
        }
        this.dsum[n] = 0;
        this.narc2(n, 9);
        // Sort the results array before printing
        this.results.sort((a, b) => a - b);
        // Loop over the same length 'n' numbers to print all found numbers on a single line separated by a space.
        let output = `length ${n}: `;
        for (let j = 0; j < this.results.length; j++) {
            output += this.results[j] + " ";
        }
        console.log(output);
    }
}

//@ts-ignore
const narc = new Narcissistics(8);
for (let i = 1; i <= narc.max_len; i++) {
    narc.show(i);
}