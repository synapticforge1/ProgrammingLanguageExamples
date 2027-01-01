// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): fields are declared in the class body, because Node only strips types.
class Combinations {
    private combination: number[];

    private m: number;
    private n: number;

    constructor(m: number, n: number) {
        this.m = m;
        this.n = n;
        this.combination = new Array(m);
        this.generate(0);
    }

    private generate(k: number): void {
        if (k >= this.m) {
            console.log(this.combination.join(' '));
        } else {
            for (let j = 0; j < this.n; j++) {
                if (k === 0 || j > this.combination[k - 1]) {
                    this.combination[k] = j;
                    this.generate(k + 1);
                }
            }
        }
    }
}

(function main(): void {
    new Combinations(3, 5);
})();
