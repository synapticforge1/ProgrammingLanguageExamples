(function main() {
  let e0: number = 0;
  let e: number = 2;
  let n: number = 0;
  let fact: number = 1;
  while (e - e0 > 1e-15) {
    e0 = e;
    n += 1;
    fact *= 2 * n * (2 * n + 1);
    e += (2.0 * n + 2) / fact;
  }
  console.log(`Computed e = ${e}`);
  console.log(`Real e = ${Math.E}`);
  console.log(`Error = ${Math.E - e}`);
  console.log(`Number of iterations = ${n}`);
})();