// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): value and delta are rounded to 14 significant digits (toPrecision; the values here are never exact ties), because the last digits depend on the platform math library.
// Changed (D92): fields are declared in the class body, because Node only strips types.
class I {
    value: number;
    delta: number;

    constructor(value: number = 0.0, delta: number = 0.0) {
        this.value = value;
        this.delta = delta;
        this.delta = Math.abs(delta);
    }

    private formatNum(n: number): string {
        // Ensures integers show as 100.0 to match Python repr
        n = Number(n.toPrecision(14));
        return Number.isInteger(n) ? n.toFixed(1) : n.toString();
    }

    add(other: I): I {
        return new I(
            this.value + other.value, 
            Math.sqrt(Math.pow(this.delta, 2) + Math.pow(other.delta, 2))
        );
    }

    sub(other: I): I {
        return new I(
            this.value - other.value,
            Math.sqrt(Math.pow(this.delta, 2) + Math.pow(other.delta, 2))
        );
    }

    pow(c: number): I {
        const f = Math.pow(this.value, c);
        return new I(f, f * c * (this.delta / this.value));
    }

    toString(): string {
        return `I(value=${this.formatNum(this.value)}, delta=${this.formatNum(this.delta)})`;
    }
}

function distance(p1: [I, I], p2: [I, I]): I {
    const dx = p1[0].sub(p2[0]);
    const dy = p1[1].sub(p2[1]);
    return dx.pow(2).add(dy.pow(2)).pow(0.5);
}

const x1 = new I(100, 1.1);
const x2 = new I(200, 2.2);
const y1 = new I(50, 1.2);
const y2 = new I(100, 2.3);

const p1: [I, I] = [x1, y1];
const p2: [I, I] = [x2, y2];
const d = distance(p1, p2);

console.log(`Distance between points`);
console.log(`  p1: (${p1[0]}, ${p1[1]})`);
console.log(`  and p2: (${p2[0]}, ${p2[1]})`);
console.log(`  = ${d}`);