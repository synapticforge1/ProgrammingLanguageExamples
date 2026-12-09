#! deno run
function Invsqr(n: number): number {
        return 1 / (n * n);
}
    
(function main(): void {
let start: number = 1, end: number = 1000;
let sum: number = 0.0;
for (let i: number = start; i <= end; i++) {
        sum += Invsqr(i);
}
console.log(sum.toFixed(14));
}
).call(this)