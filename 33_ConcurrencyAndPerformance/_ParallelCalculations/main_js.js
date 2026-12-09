// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for Bun (worker_threads in one file, the Python version's algorithm and data). See ATTRIBUTION.md.
import { Worker, isMainThread, parentPort, workerData } from "node:worker_threads";

const numbers = [
    112272537195293,
    112582718962171,
    112272537095293,
    115280098190773,
    115797840077099,
    1099726829285419,
];

function lowestFactor(n, start = 3) {
    if (n % 2 === 0) return 2;
    const searchMax = Math.floor(Math.sqrt(n)) + 1;
    for (let i = start; i < searchMax; i += 2) {
        if (n % i === 0) return i;
    }
    return n;
}

function primeFactors(n, lowest) {
    const pf = [];
    while (n > 1) {
        pf.push(lowest);
        n /= lowest;
        lowest = lowestFactor(n, Math.max(lowest, 3));
    }
    return pf;
}

if (isMainThread) {
    // One worker per number; Promise.all keeps the input order.
    const lowest = await Promise.all(numbers.map(num => new Promise((resolve, reject) => {
        const worker = new Worker(new URL(import.meta.url), { workerData: num });
        worker.on("message", resolve);
        worker.on("error", reject);
    })));

    console.log("For these numbers:");
    console.log(numbers.join("\n"));

    let best = 0;
    for (let i = 1; i < numbers.length; i++) {
        if (lowest[i] > lowest[best] || (lowest[i] === lowest[best] && numbers[i] > numbers[best])) best = i;
    }
    console.log(`The one with the largest minimum prime factor is ${numbers[best]}:`);
    console.log(`All its prime factors in order are: [${primeFactors(numbers[best], lowest[best]).join(", ")}]`);
} else {
    parentPort.postMessage(lowestFactor(workerData));
}
