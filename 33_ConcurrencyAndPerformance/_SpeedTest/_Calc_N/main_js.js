// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_ts.ts.
// The answers stay below 2^53 (the largest is about 2.5e13), so plain numbers are exact.
const os = require("node:os");
const { Worker, isMainThread, parentPort, workerData } = require("node:worker_threads");

function partial(n, a1) {
  let acc = 0;
  const r1 = n - a1;
  for (let a2 = a1; a2 <= Math.trunc(r1 / 7); a2++) {
    const r2 = r1 - a2, x2 = a1 ^ a2;
    for (let a3 = a2; a3 <= Math.trunc(r2 / 6); a3++) {
      const r3 = r2 - a3, x3 = x2 ^ a3;
      for (let a4 = a3; a4 <= Math.trunc(r3 / 5); a4++) {
        const r4 = r3 - a4, x4 = x3 ^ a4;
        for (let a5 = a4; a5 <= Math.trunc(r4 / 4); a5++) {
          const r5 = r4 - a5, x5 = x4 ^ a5;
          for (let a6 = a5; a6 <= Math.trunc(r5 / 3); a6++) {
            const r6 = r5 - a6, x6 = x5 ^ a6;
            for (let a7 = a6; a7 <= Math.trunc(r6 / 2); a7++) {
              acc += x6 ^ a7 ^ (r6 - a7);
            }
          }
        }
      }
    }
  }
  return acc;
}

if (isMainThread) {
  // One worker per CPU core; each takes a1 = first, first + step, ...
  const calcN = (n) => new Promise((resolve) => {
    const t1 = process.hrtime.bigint();
    const cores = os.cpus().length;
    let total = 0, done = 0;
    for (let k = 0; k < cores; k++) {
      const w = new Worker(__filename, { workerData: { n, first: 1 + k, step: cores } });
      w.on("message", (sum) => {
        total += sum;
        if (++done === cores) {
          console.log(`n = ${n}, ans = ${total}`);
          console.error(`n = ${n}, cost = ${(Number(process.hrtime.bigint() - t1) / 1e9).toFixed(6)}s`);
          resolve();
        }
      });
      w.on("error", (err) => console.error(err));
    }
  });
  (async () => {
    for (const n of [100, 160, 300, 400, 500, 600]) await calcN(n);
  })();
} else {
  const { n, first, step } = workerData;
  let sum = 0;
  for (let a1 = first; a1 <= Math.trunc(n / 8); a1 += step) sum += partial(n, a1);
  parentPort.postMessage(sum);
}
