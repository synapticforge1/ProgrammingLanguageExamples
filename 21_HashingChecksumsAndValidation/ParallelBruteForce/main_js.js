// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One worker thread per first letter; the main thread prints in the task's hash order.
import { createHash } from "node:crypto";
import { Worker, isMainThread, parentPort, workerData } from "node:worker_threads";

const hashes = [
  "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
  "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
  "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
];

function brute(firstLetterAscii) {
  const found = [];
  const letters = Buffer.alloc(5);
  letters[0] = firstLetterAscii;
  for (let i = 97; i < 123; i++) {
    letters[1] = i;
    for (let j = 97; j < 123; j++) {
      letters[2] = j;
      for (let k = 97; k < 123; k++) {
        letters[3] = k;
        for (let l = 97; l < 123; l++) {
          letters[4] = l;
          const digest = createHash("sha256").update(letters).digest("hex");
          if (hashes.includes(digest)) found.push([letters.toString("ascii"), digest]);
        }
      }
    }
  }
  return found;
}

if (isMainThread) {
  const workers = [];
  for (let c = 97; c < 123; c++) {
    workers.push(new Promise((resolve, reject) => {
      const w = new Worker(new URL(import.meta.url), { workerData: c });
      w.on("message", resolve);
      w.on("error", reject);
    }));
  }
  const found = (await Promise.all(workers)).flat();
  for (const h of hashes) {
    for (const [password, digest] of found) {
      if (digest === h) console.log(`${password} => ${digest}`);
    }
  }
} else {
  parentPort.postMessage(brute(workerData));
}
