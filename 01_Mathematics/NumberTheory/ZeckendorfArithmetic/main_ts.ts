// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Zeckendorf {
    private dLen: number;
    private dVal: bigint;

    constructor(x: string = '0') {
        let q = 1n;
        let i = x.length - 1;
        this.dLen = Math.floor(i / 2);
        this.dVal = 0n;
        while (i >= 0) {
            this.dVal = this.dVal + BigInt(x.charCodeAt(i) - '0'.charCodeAt(0)) * q;
            q = q * 2n;
            i = i - 1;
        }
    }

    private a(n: number): void {
        let i = n;
        while (true) {
            if (this.dLen < i) {
                this.dLen = i;
            }
            let j = Number((this.dVal >> BigInt(i * 2)) & 3n);
            if (j === 0 || j === 1) {
                return;
            }
            if (j === 2) {
                if (Number((this.dVal >> BigInt((i + 1) * 2)) & 1n) !== 1) {
                    return;
                }
                this.dVal = this.dVal + (1n << BigInt(i * 2 + 1));
                return;
            }
            if (j === 3) {
                let temp = 3n << BigInt(i * 2);
                temp = temp ^ -1n;
                this.dVal = this.dVal & temp;
                this.b((i + 1) * 2);
            }
            i = i + 1;
        }
    }

    private b(pos: number): void {
        if (pos === 0) {
            this.inc();
            return;
        }
        if (Number((this.dVal >> BigInt(pos)) & 1n) === 0) {
            this.dVal = this.dVal + (1n << BigInt(pos));
            this.a(Math.floor(pos / 2));
            if (pos > 1) {
                this.a(Math.floor(pos / 2) - 1);
            }
        } else {
            let temp = 1n << BigInt(pos);
            temp = temp ^ -1n;
            this.dVal = this.dVal & temp;
            this.b(pos + 1);
            this.b(pos - (pos > 1 ? 2 : 1));
        }
    }

    private c(pos: number): void {
        if (Number((this.dVal >> BigInt(pos)) & 1n) === 1) {
            let temp = 1n << BigInt(pos);
            temp = temp ^ -1n;
            this.dVal = this.dVal & temp;
            return;
        }
        this.c(pos + 1);
        if (pos > 0) {
            this.b(pos - 1);
        } else {
            this.inc();
        }
    }

    private inc(): void {
        this.dVal = this.dVal + 1n;
        this.a(0);
    }

    public add(rhs: Zeckendorf): Zeckendorf {
        let copy = new Zeckendorf(this.toString());
        let rhs_dVal = rhs.dVal;
        let limit = (rhs.dLen + 1) * 2;
        for (let gn = 0; gn < limit; gn++) {
            if (Number((rhs_dVal >> BigInt(gn)) & 1n) === 1) {
                copy.b(gn);
            }
        }
        return copy;
    }

    public sub(rhs: Zeckendorf): Zeckendorf {
        let copy = new Zeckendorf(this.toString());
        let rhs_dVal = rhs.dVal;
        let limit = (rhs.dLen + 1) * 2;
        for (let gn = 0; gn < limit; gn++) {
            if (Number((rhs_dVal >> BigInt(gn)) & 1n) === 1) {
                copy.c(gn);
            }
        }
        while ((Number((copy.dVal >> BigInt((copy.dLen * 2) & 31)) & 3n) === 0) || (copy.dLen === 0)) {
            copy.dLen = copy.dLen - 1;
        }
        return copy;
    }

    public mul(rhs: Zeckendorf): Zeckendorf {
        let na = new Zeckendorf(rhs.toString());
        let nb = new Zeckendorf(rhs.toString());
        let nr = new Zeckendorf();
        let dVal = this.dVal;
        for (let i = 0; i < (this.dLen + 1) * 2; i++) {
            if (Number((dVal >> BigInt(i)) & 1n) > 0) {
                nr = nr.add(nb);
            }
            let nt = new Zeckendorf(nb.toString());
            nb = nb.add(na);
            na = nt;
        }
        return nr;
    }

    public toString(): string {
        const dig = ["00", "01", "10"];
        const dig1 = ["", "1", "10"];

        if (this.dVal === 0n) {
            return '0';
        }
        let idx = Number((this.dVal >> BigInt((this.dLen * 2) & 31)) & 3n);
        let sb = dig1[idx];
        let i = this.dLen - 1;
        while (i >= 0) {
            idx = Number((this.dVal >> BigInt(i * 2)) & 3n);
            sb = sb + dig[idx];
            i = i - 1;
        }
        return sb;
    }
}

(function main() {
    console.log("Addition:");
    let g = new Zeckendorf("10");
    g = g.add(new Zeckendorf("10"));
    console.log(g.toString());
    g = g.add(new Zeckendorf("10"));
    console.log(g.toString());
    g = g.add(new Zeckendorf("1001"));
    console.log(g.toString());
    g = g.add(new Zeckendorf("1000"));
    console.log(g.toString());
    g = g.add(new Zeckendorf("10101"));
    console.log(g.toString());
    console.log("");

    console.log("Subtraction:");
    g = new Zeckendorf("1000");
    g = g.sub(new Zeckendorf("101"));
    console.log(g.toString());
    g = new Zeckendorf("10101010");
    g = g.sub(new Zeckendorf("1010101"));
    console.log(g.toString());
    console.log("");

    console.log("Multiplication:");
    g = new Zeckendorf("1001");
    g = g.mul(new Zeckendorf("101"));
    console.log(g.toString());
    g = new Zeckendorf("101010");
    g = g.add(new Zeckendorf("101"));
    console.log(g.toString());
}).call()