class Complex {
        constructor(public r: number, public i: number) {}
    
        toString(): string {
            if (this.i === 0) return this.r.toString();
            if (this.r === 0) return this.i.toString() + 'i';
            return `${this.r} + ${this.i}i`;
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
            console.log([1, ...unityRoots(i)].map(x => x.toString()).join(', '));
        }
        console.log([1, ...unityRoots(5)].map(x => x.toString()).join(', '));
})() 