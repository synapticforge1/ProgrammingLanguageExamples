// Original example from this collection (not a Rosetta Code task): miniMiner
// Existing TypeScript version from this collection (written before the 18-language conversion).
// Changed (D92): Node's standard library replaces Deno's.
import { availableParallelism } from "node:os";
import process from "node:process";
import { Worker } from "node:worker_threads";

// 1 zero -> average guesses req'd = 16
// 2 zero -> average guesses req'd = 295
// 3 zero -> average guesses req'd = 8,362
// 4 zero -> average guesses req'd = 23,109
// 5 zero -> average guesses req'd = 1,860,935
// 6 zero -> average guesses req'd = 6,085,416
// 7 zero -> average guesses req'd = 442,079,530
// 8 zero -> average guesses req'd = 4,294,967,296
const text = "Rosetta code";
const difficulty = "000000";
const rangeLimit = 13000000;
const numWorkers = availableParallelism();

console.error(`Mining: Using ${numWorkers} threads...`);
const startTime = performance.now();
const workers: Worker[] = [];
let pending = numWorkers;
let best: { nonce: number; hash: string } | null = null;

for (let i = 0; i < numWorkers; i++) {
  // Pointing to a DIFFERENT file prevents the recursive loop
  const worker = new Worker(new URL("./worker.ts", import.meta.url), {
    workerData: { text, difficulty, startNonce: i, stepBy: numWorkers, limit: rangeLimit },
  });

  worker.on("message", ({ nonce, hash }) => {
    // Keep the smallest nonce found by any worker, so the result is the same on every run
    if (nonce !== null && (best === null || nonce < best.nonce)) {
      best = { nonce, hash };
    }
    // Wait until every worker has reported
    if (--pending > 0) return;

    const duration = ((performance.now() - startTime) / 1000).toFixed(2);
    workers.forEach(w => w.terminate());
    console.log("Starting PASS 1: Even numbers only...");
    if (best === null) {
      console.log("Even Pass failed. Starting PASS 2: Odd numbers only...");
      console.log(`No hash found within the range 0-${rangeLimit}`);
    } else if (best.nonce % 2 === 0) {
      console.log(`Success! Found in Even Pass. Nonce: ${best.nonce}`);
    } else {
      console.log("Even Pass failed. Starting PASS 2: Odd numbers only...");
      console.log(`Success! Found in Odd Pass. Nonce: ${best.nonce}`);
    }
    if (best !== null) console.error(`Hash: ${best.hash}`);
    console.error(`Time: ${duration}s`);
    process.exit(0);
  });

  workers.push(worker);
}
