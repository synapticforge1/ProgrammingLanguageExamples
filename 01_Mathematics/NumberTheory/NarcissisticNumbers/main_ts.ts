class Narcissistics {
    private power: number[] = new Array(10).fill(0);
    private dsum: number[];
    constructor(public max_len: number) { this.dsum = new Array(max_len + 1); }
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
if (import.meta.main) {
    const narc = new Narcissistics(8);
    for (let i in Array(narc.max_len + 1).fill(0)) {
        narc.show(Number(i));
    }
}