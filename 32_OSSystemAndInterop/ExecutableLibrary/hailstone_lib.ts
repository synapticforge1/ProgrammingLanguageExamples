function hailstone(n: number): number[] {
    const seq: number[] = [n];
    while (n > 1) {
        n = n & 1 ? 3 * n + 1 : Math.floor(n / 2);
        seq.push(n);
    }
    return seq;
}

(function main() {
    const h = hailstone(27);
    console.assert(h.length === 112 && 
                   JSON.stringify(h.slice(0, 4)) === JSON.stringify([27, 82, 41, 124]) && 
                   JSON.stringify(h.slice(-4)) === JSON.stringify([8, 4, 2, 1]));

    let maxLength = 0;
    let maxNumber = 0;

    for (let i = 1; i < 100000; i++) {
        const length = hailstone(i).length;
        if (length > maxLength) {
            maxLength = length;
            maxNumber = i;
        }
    }

    console.log(`Maximum length ${maxLength} was found for hailstone(${maxNumber}) for numbers <100,000`);
}).call()

