// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class NthRoot {
  static nthRoot(precision: number): (n: number) => (x: number) => number {
    return (n: number) => (x: number) => {
      let a = x / n;
      let b: number;
      do {
        b = (1 / n) * ((n - 1) * a + x / Math.pow(a, n - 1));
        if (Math.abs(a - b) < 1 / Math.pow(10, precision)) break;
        a = b;
      } while (true);
      return b;
    };
  }

  static printNthRootTable(header: string, inputs: [number, number, number][]) {
    console.log(header);
    console.log("-".repeat(50));

    inputs.forEach(([precision, n, x]) => {
      const rootDescription = `${NthRoot.rootName(n)} of ${x} at precision ${precision}`;
      const result = NthRoot.nthRoot(precision)(n)(x);
      console.log(`${rootDescription.padEnd(40)} -> ${result.toFixed(precision)}`);
    });
  }

  static rootName(n: number): string {
    switch (n) {
      case 1:
        return "identity";
      case 2:
        return "square root";
      case 3:
        return "cube root";
      default:
        return `${n}th root`;
    }
  }
}

function main() {
  NthRoot.printNthRootTable("Nth Root:", [
    [10, 5, 34],
    [20, 10, 42],
    [30, 2, 5],
  ]);
}

main();

