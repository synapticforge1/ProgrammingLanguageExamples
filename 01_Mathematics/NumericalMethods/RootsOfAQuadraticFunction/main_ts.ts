class Complex {
    constructor(public r: number, public i: number) {}

    toString(): string {
        if (this.i === 0) return this.r.toString();
        if (this.r === 0) return `${this.i}i`;
        return `${this.r} + ${this.i}i`;
    }
}

class Solution {
    constructor(public x1: any, public x2: any) {}

    toString(): string {
        return this.x1 === this.x2 ? `X1,2 = ${this.x1}` : `X1 = ${this.x1}, X2 = ${this.x2}`;
    }
}

class Equation {
    private _quadraticRoots: Solution | null = null;

    constructor(public a: number, public b: number, public c: number) {}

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
        return `Equation(${this.a}, ${this.b}, ${this.c})`;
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