// 1 zero -> average guesses req'd = 16
// 2 zero -> average guesses req'd = 295
// 3 zero -> average guesses req'd = 8,362
// 4 zero -> average guesses req'd = 23,109
// 5 zero -> average guesses req'd = 1,860,935
// 6 zero -> average guesses req'd = 6,085,416
// 7 zero -> average guesses req'd = 442,079,530
// 8 zero -> average guesses req'd = 4,294,967,296
const text = "Rosetta code";
const difficulty = "0000000";
const rangeLimit = 442079530;
const numWorkers = navigator.hardwareConcurrency || 4;

console.log(`Deno Mining: Using ${numWorkers} threads...`);
const startTime = performance.now();
const workers: Worker[] = [];

for (let i = 0; i < numWorkers; i++) {
  // Pointing to a DIFFERENT file prevents the recursive loop
  const worker = new Worker(new URL("./worker.ts", import.meta.url).href, {
    type: "module",
  });

  worker.onmessage = (e) => {
    const { nonce, hash } = e.data;
    if (nonce !== null) {
      const duration = ((performance.now() - startTime) / 1000).toFixed(2);
      console.log(`\nSuccess! Nonce: ${nonce}`);
      console.log(`Hash: ${hash}`);
      console.log(`Time: ${duration}s`);
      
      workers.forEach(w => w.terminate());
      Deno.exit(0);
    }
  };

  worker.postMessage({ 
    text, 
    difficulty, 
    startNonce: i, 
    stepBy: numWorkers, 
    limit: rangeLimit 
  });
  
  workers.push(worker);
}