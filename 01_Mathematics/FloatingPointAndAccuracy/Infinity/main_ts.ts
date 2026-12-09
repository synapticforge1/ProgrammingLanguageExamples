(function main() {
        const p = Number.POSITIVE_INFINITY; // +∞
        console.log(!Number.isFinite(p)); // true
        console.log(Number.isFinite(p)); // false
        console.log(`${p < 0} ${p > 0}`);  // false true
    
        const n = Number.NEGATIVE_INFINITY; // -∞
        console.log(!Number.isFinite(n)); // true
        console.log(Number.isFinite(n)); // false
        console.log(`${n < 0} ${n > 0}`);  // true false
})();