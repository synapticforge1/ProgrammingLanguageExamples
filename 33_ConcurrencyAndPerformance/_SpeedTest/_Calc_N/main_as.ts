// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_ts.ts.
// Single-threaded (WASI has no threads): the first-level values a1 are summed in one loop instead of in worker threads.
// The loop counters fit in i32 (n <= 600); only the sum is i64.
function partial(n: i32, a1: i32): i64 {
  let acc: i64 = 0;
  const r1: i32 = n - a1;
  for (let a2: i32 = a1; a2 <= r1 / 7; a2++) {
    const r2: i32 = r1 - a2;
    const x2: i32 = a1 ^ a2;
    for (let a3: i32 = a2; a3 <= r2 / 6; a3++) {
      const r3: i32 = r2 - a3;
      const x3: i32 = x2 ^ a3;
      for (let a4: i32 = a3; a4 <= r3 / 5; a4++) {
        const r4: i32 = r3 - a4;
        const x4: i32 = x3 ^ a4;
        for (let a5: i32 = a4; a5 <= r4 / 4; a5++) {
          const r5: i32 = r4 - a5;
          const x5: i32 = x4 ^ a5;
          for (let a6: i32 = a5; a6 <= r5 / 3; a6++) {
            const r6: i32 = r5 - a6;
            const x6: i32 = x5 ^ a6;
            for (let a7: i32 = a6; a7 <= r6 / 2; a7++) {
              const a8: i32 = r6 - a7;
              acc += <i64>(x6 ^ a7 ^ a8);
            }
          }
        }
      }
    }
  }
  return acc;
}

function calcN(n: i32): void {
  const t1: i64 = Date.now();
  let ans: i64 = 0;
  const maxA1: i32 = n / 8;
  for (let a1: i32 = 1; a1 <= maxA1; a1++) ans += partial(n, a1);
  console.log("n = " + n.toString() + ", ans = " + ans.toString());
  process.stderr.write("n = " + n.toString() + ", cost = " + (<f64>(Date.now() - t1) / 1000.0).toString() + "s\n");
}

calcN(100);
calcN(160);
calcN(300);
calcN(400);
calcN(500);
calcN(600);
