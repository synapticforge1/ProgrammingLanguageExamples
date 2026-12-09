function sd1(numbers: number[]): [number, number] {
    if (numbers.length > 0) {
        const mean = numbers.reduce((a, b) => a + b) / numbers.length;
        const sd = Math.sqrt(numbers.reduce((acc, n) => acc + Math.pow(n - mean, 2), 0) / numbers.length);
        return [sd, mean];
    } else {
        return [0, 0];
    }
}

function sd2(numbers: number[]): [number, number] {
    if (numbers.length > 0) {
        let sx = 0;
        let sxx = 0;
        let n = 0;
        for (const x of numbers) {
            sx += x;
            sxx += x * x;
            n += 1;
        }
        const sd = Math.sqrt((n * sxx - sx * sx)) / n;
        return [sd, sx / n];
    } else {
        return [0, 0];
    }
}

function histogram(numbers: number[]): void {
    const h: number[] = new Array(10).fill(0);
    const maxwidth = 50; // characters
    for (const n of numbers) {
        h[Math.floor(n * 10)] += 1;
    }
    const mx = Math.max(...h);
    console.log();
    for (let n = 0; n < h.length; n++) {
        console.log(`${(n / 10).toFixed(1)}: ${''.padStart(Math.floor((h[n] / mx) * maxwidth), '+')}`);
    }
    console.log();
}

(function main(): void {
    for (let i = 1; i <= 5; i++) {
        const n = Array.from({ length: Math.pow(10, i) }, () => Math.random());
        console.log(`\n##\n## ${Math.pow(10, i)} numbers\n##`);
        const [sd1Result, mean1] = sd1(n);
        console.log(`  Naive  method: sd: ${sd1Result.toFixed(6)}, mean: ${mean1.toFixed(6)}`);
        const [sd2Result, mean2] = sd2(n);
        console.log(`  Second method: sd: ${sd2Result.toFixed(6)}, mean: ${mean2.toFixed(6)}`);
        histogram(n);
    }
})()