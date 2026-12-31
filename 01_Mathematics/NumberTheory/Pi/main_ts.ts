// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class PiGenerator {
    private q: bigint = 1n;
    private r: bigint = 0n;
    private t: bigint = 1n;
    private k: bigint = 1n;
    private n: bigint = 3n;
    private l: bigint = 3n;

    next(): number {
        while (true) {
            if (4n * this.q + this.r - this.t < this.n * this.t) {
                const result = Number(this.n);
                const nr = 10n * (this.r - this.n * this.t);
                this.n = (10n * (3n * this.q + this.r)) / this.t - 10n * this.n;
                this.q *= 10n;
                this.r = nr;
                return result;
            } else {
                const nr = (2n * this.q + this.r) * this.l;
                const nn = (this.q * (7n * this.k) + 2n + (this.r * this.l)) / (this.t * this.l);
                this.q *= this.k;
                this.t *= this.l;
                this.l += 2n;
                this.k++;
                this.n = nn;
                this.r = nr;
            }
        }
    }
}

function main(): void {
    const piGenerator = new PiGenerator();
    let line = '';
    for (let count = 0; count < 1000; count++) {
        line += piGenerator.next().toString();
        if ((count + 1) % 40 === 0) {
            console.log(line);
            line = '';
        }
    }
    if (line !== '') {
        console.log(line);
    }
}

main();

