const sdState = {
  sum: 0,
  sum2: 0,
  n: 0
};

function sd(x: number): number {
  sdState.sum += x;
  sdState.sum2 += x * x;
  sdState.n += 1;
  const { sum, sum2, n } = sdState;
  return Math.sqrt(sum2 / n - sum * sum / n / n);
}

(function main() {
  for (const value of [2, 4, 4, 4, 5, 5, 7, 9]) {
    console.log(`${value}, ${sd(value)}`);
  }
})();