// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Existing TypeScript version from this collection (written before the 18-language conversion).
// @ts-ignore
import * as os from 'node:os';
// @ts-ignore
import process from 'node:process';
//@ts-ignore
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';

function timenow(): number {
    return Number(process.hrtime.bigint()) / 1_000_000_000; // Convert nanoseconds to seconds
}

if (isMainThread) {
    function calcN(n: number): Promise<void> {
        return new Promise((resolve) => {
            const t1: number = timenow();
            let ans: number = 0;
            const maxA1 = Math.trunc(n / 8);
            if (maxA1 === 0) {
                console.log(`n = ${n}, ans = ${ans}`);
                console.error(`n = ${n}, cost = ${(timenow() - t1).toFixed(6)}s`);
                resolve();
                return;
            }
            const numThreads = Math.max(1, Math.min(os.cpus().length, Math.ceil(maxA1 / 2))); // Limit threads for small n
            const tasksPerThread = n < 200 ? 1 : Math.max(2, Math.min(32, Math.trunc(n / 25))); // Dynamic task count
            const totalTasks = numThreads * tasksPerThread;
            const chunkSize = Math.max(1, Math.ceil(maxA1 / totalTasks));
            const workers: Worker[] = [];
            let completed = 0;
            let totalAns = 0;

            for (let start = 1; start <= maxA1; start += chunkSize) {
                const end = Math.min(start + chunkSize - 1, maxA1);
                // @ts-ignore
                const worker = new Worker(import.meta.filename, {
                    workerData: { n, start, end }
                });
                workers.push(worker);
                worker.on('message', (partialAns: number) => {
                    totalAns += partialAns;
                    completed++;
                    if (completed === workers.length) {
                        console.log(`n = ${n}, ans = ${totalAns}`);
                        console.error(`n = ${n}, cost = ${(timenow() - t1).toFixed(6)}s`);
                        workers.forEach(w => w.terminate());
                        resolve();
                    }
                });
                // @ts-ignore
                worker.on('error', (err) => {
                    console.error(err);
                });
            }
        });
    }

    async function main(): Promise<void> {
        await calcN(100);
        await calcN(160);
        await calcN(300);
        await calcN(400);
        await calcN(500);
        await calcN(600);
    }

    main();
} else {
    const { n, start, end }: { n: number; start: number; end: number } = workerData;
    let partialAns: number = 0;
    let a1: number = start;
    while (a1 <= end) {
        const r1 = n - a1;
        let a2: number = a1;
        const maxA2 = Math.trunc(r1 / 7);
        while (a2 <= maxA2) {
            const r2 = r1 - a2;
            let a3: number = a2;
            const maxA3 = Math.trunc(r2 / 6);
            while (a3 <= maxA3) {
                const r3 = r2 - a3;
                let a4: number = a3;
                const maxA4 = Math.trunc(r3 / 5);
                while (a4 <= maxA4) {
                    const r4 = r3 - a4;
                    let a5: number = a4;
                    const maxA5 = Math.trunc(r4 / 4);
                    while (a5 <= maxA5) {
                        const r5 = r4 - a5;
                        let a6: number = a5;
                        const maxA6 = Math.trunc(r5 / 3);
                        while (a6 <= maxA6) {
                            const r6 = r5 - a6;
                            let a7: number = a6;
                            const maxA7 = Math.trunc(r6 / 2);
                            while (a7 <= maxA7) {
                                const a8 = r6 - a7;
                                partialAns += a1 ^ a2 ^ a3 ^ a4 ^ a5 ^ a6 ^ a7 ^ a8;
                                a7++;
                            }
                            a6++;
                        }
                        a5++;
                    }
                    a4++;
                }
                a3++;
            }
            a2++;
        }
        a1++;
    }
    parentPort!.postMessage(partialAns);
}