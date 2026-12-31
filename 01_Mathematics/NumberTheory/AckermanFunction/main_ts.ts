// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function ack(m: number, n: number): number {
    if (m == 0) {
        return n + 1;
    } else if (n == 0) {
        return ack(m - 1, 1);
    } else {
        return ack(m - 1, ack(m, n - 1));
    }
}

(function main() {
    for (let m in Array(5).fill(0)) {
        for (let n in Array(5-Number(m)).fill(0)) {
            let result = ack(Number(m), Number(n));
            console.log(`A(${m}, ${n}) = ${result}`);
        }
    }
})()