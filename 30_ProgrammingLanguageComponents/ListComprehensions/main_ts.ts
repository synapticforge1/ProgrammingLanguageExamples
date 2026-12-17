// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Define the Triple type
type Triple = [number, number, number];

/**
 * Helper to format the output to match Python/Rust:
 * [(3, 4, 5), (5, 12, 13), ...]
 */
const formatTriples = (triples: Triple[]): string => {
  const inner = triples
    .map(t => `(${t[0]}, ${t[1]}, ${t[2]})`)
    .join(", ");
  return `[${inner}]`;
};

// ... (keep your existing range, pts1, pts2, pts3, concatMap, and bindList functions) ...

const range = (start: number, end: number): number[] =>
  Array.from({ length: end - start }, (_, i) => start + i);

const pts1 = (n: number): Triple[] => {
  const m = 1 + n;
  return range(1, m).flatMap(x =>
    range(x, m).flatMap(y =>
      range(y, m).flatMap(z => (x ** 2 + y ** 2 === z ** 2 ? [[x, y, z] as Triple] : []))
    )
  );
};

const pts2 = (n: number): Triple[] => {
  const m = 1 + n;
  // Specify <number, Triple> so TypeScript knows what 'f' will return
  return bindList<number, Triple>(range(1, m))(x =>
    bindList<number, Triple>(range(x, m))(y =>
      bindList<number, Triple>(range(y, m))(z => 
        (x ** 2 + y ** 2 === z ** 2 ? [[x, y, z] as Triple] : [])
      )
    )
  );
};

const pts3 = (n: number): Triple[] => {
  const m = 1 + n;
  // Explicitly tell concatMap it's returning Triple[]
  return concatMap<number, Triple>((x: number) =>
    concatMap<number, Triple>((y: number) =>
      concatMap<number, Triple>((z: number) =>
        (x ** 2 + y ** 2 === z ** 2 ? [[x, y, z] as Triple] : [])
      )(range(y, m))
    )(range(x, m))
  )(range(1, m));
};

const concatMap = <A, B>(f: (x: A) => B[]) => (xs: A[]): B[] =>
  xs.map(f).reduce((a, b) => a.concat(b), [] as B[]);

const bindList = <A, B>(xs: A[]) => (f: (x: A) => B[]): B[] =>
  xs.map(f).reduce((a, b) => a.concat(b), [] as B[]);

// Updated Main Execution for formatting
(function main() {
  const n = 20;
  console.log("Triples1:", formatTriples(pts1(n)));
  console.log("Triples2:", formatTriples(pts2(n)));
  console.log("Triples3:", formatTriples(pts3(n)));
})();