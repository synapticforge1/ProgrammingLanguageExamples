// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore: Deno JSR import
import { Worker, isMainThread, parentPort, workerData } from "node:worker_threads";

const numbers: number[] = [
    112272537195293,
    112582718962171,
    112272537095293,
    115280098190773,
    115797840077099,
    1099726829285419
];

function lowestFactor(n: number, start: number = 3): number {
    if (n % 2 === 0) return 2;
    const searchMax = Math.floor(Math.sqrt(n)) + 1;
    for (let i = start; i < searchMax; i += 2) {
        if (n % i === 0) return i;
    }
    return n;
}

function primeFactors(n: number, lowest: number): number[] {
    const pf: number[] = [];
    let currentN = n;
    let currentLowest = lowest;
    while (currentN > 1) {
        pf.push(currentLowest);
        currentN /= currentLowest;
        currentLowest = lowestFactor(currentN, Math.max(currentLowest, 3));
    }
    return pf;
}

if (isMainThread) {
    console.log('For these numbers:');
    console.log(numbers.join('\n'));

    const workerPromises = numbers.map(num => {
        return new Promise<number>((resolve) => {
            const worker = new Worker(new URL(import.meta.url), { workerData: num });
            worker.on('message', resolve);
        });
    });

    const firstFactors = await Promise.all(workerPromises);

    // Find the number with the largest minimum prime factor
    let maxLowFactor = -1;
    let targetNumber = -1;

    for (let i = 0; i < numbers.length; i++) {
        if (firstFactors[i] > maxLowFactor) {
            maxLowFactor = firstFactors[i];
            targetNumber = numbers[i];
        }
    }

    const allFactors = primeFactors(targetNumber, maxLowFactor);

    console.log(`The one with the largest minimum prime factor is ${targetNumber}:`);
    console.log(`All its prime factors in order are: [${allFactors.join(', ')}]`);

} else {
    parentPort?.postMessage(lowestFactor(workerData));
}