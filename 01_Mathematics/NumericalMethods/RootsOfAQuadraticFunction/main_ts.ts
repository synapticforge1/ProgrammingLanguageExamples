// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): whole numbers print with ".0" and the exponent has two digits (1e-09). Changed (D74): each number prints rounded to 14 significant digits (num), because the last digits depend on which form of the formula a language uses.
// Changed (D92): fields are declared in the class body, because Node only strips types.

// 14 significant digits (D74; the values here are never exact ties), shortest form, written like Python's repr
function num(x: any): string {
    if (typeof x !== "number") return String(x);
    const s = String(Number(x.toPrecision(14))).replace(/e-(\d)$/, "e-0$1");
    return /[.e]/.test(s) ? s : s + ".0";
}

class Complex {
    r: number;
    i: number;

    constructor(r: number, i: number) {
        this.r = r;
        this.i = i;
    }

    toString(): string {
        if (this.i === 0) return num(this.r);
        if (this.r === 0) return `${num(this.i)}i`;
        return `${num(this.r)} + ${num(this.i)}i`;
    }
}

class Solution {
    x1: any;
    x2: any;

    constructor(x1: any, x2: any) {
        this.x1 = x1;
        this.x2 = x2;
    }

    toString(): string {
        return this.x1 === this.x2 ? `X1,2 = ${num(this.x1)}` : `X1 = ${num(this.x1)}, X2 = ${num(this.x2)}`;
    }
}

class Equation {
    private _quadraticRoots: Solution | null = null;

    a: number;
    b: number;
    c: number;

    constructor(a: number, b: number, c: number) {
        this.a = a;
        this.b = b;
        this.c = c;
    }

    get quadraticRoots(): Solution {
        if (this._quadraticRoots === null) {
            const _2a = this.a + this.a;
            const d = this.b * this.b - 4.0 * this.a * this.c;  // discriminant
            if (d < 0.0) {
                const r = -this.b / _2a;
                const i = Math.sqrt(-d) / _2a;
                this._quadraticRoots = new Solution(new Complex(r, i), new Complex(r, -i));
            } else {
                // avoid calculating -b +/- sqrt(d), to avoid any
                // subtractive cancellation when it is near zero.
                const r = this.b < 0.0 ? (-this.b + Math.sqrt(d)) / _2a : (-this.b - Math.sqrt(d)) / _2a;
                this._quadraticRoots = new Solution(r, this.c / (this.a * r));
            }
        }
        return this._quadraticRoots;
    }

    toString(): string {
        return `Equation(${num(this.a)}, ${num(this.b)}, ${num(this.c)})`;
    }
}

(function main() {
    const equations = [
        new Equation(1.0, 22.0, -1323.0),   // two distinct real roots
        new Equation(6.0, -23.0, 20.0),     //  with a != 1.0
        new Equation(1.0, -1.0e9, 1.0),     //  with one root near zero
        new Equation(1.0, 2.0, 1.0),        // one real root (double root)
        new Equation(1.0, 0.0, 1.0),        // two imaginary roots
        new Equation(1.0, 1.0, 1.0)         // two complex roots
    ];

    equations.forEach(eq => console.log(`${eq}\n${eq.quadraticRoots}`));
})();