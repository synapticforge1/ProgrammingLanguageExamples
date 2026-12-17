// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const reps = 10000;
let sink = 0;

function nothing(): void {}

function identity(x: number): number {
  return x;
}

function qsort(l: number[]): number[] {
  if (l.length <= 1) return l;
  return [
    ...qsort(l.slice(1).filter((y) => y < l[0])),
    l[0],
    ...qsort(l.slice(1).filter((y) => y >= l[0])),
  ];
}

function range(n: number): number[] {
  return Array.from({ length: n }, (_, i) => i);
}

// microseconds per call of f, measured with Date as in the Rosetta Code JavaScript solution
function report(label: string, f: () => number | void): void {
  const start = new Date().valueOf();
  for (let i = 0; i < reps; i++) f();
  const end = new Date().valueOf();
  console.error(`${label} takes ${((end - start) * 1000) / reps} microseconds per call`);
}

console.log("nothing() -> none");
report("nothing()", () => nothing());
console.log(`identity(1) -> ${identity(1)}`);
report("identity(1)", () => (sink += identity(1)));
console.log(`pow(2, 30) -> ${Math.pow(2, 30)}`);
report("pow(2, 30)", () => (sink += Math.pow(2, 30)));
for (let n = 0; n < 10; n++) {
  console.log(`qsort(range(${n})) -> [${qsort(range(n)).join(", ")}]`);
  report(`qsort(range(${n}))`, () => (sink += qsort(range(n)).length));
}
