// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// partitions.ts

/**
 * Ordered partitions of xs.
 */
export function partitions(xs: number[]): number[][][] {
  const n = xs.reduce((a, b) => a + b, 0);

  function go(s: number[], n: number, ys: number[]): number[][][] {
    if (ys.length === 0) return [[]];
    
    const firstY = ys[0];
    const remainingYs = ys.slice(1);
    
    return choose(s)(n)(firstY).flatMap(([l, rest]) => 
      go(rest, n - firstY, remainingYs).map(r => [l, ...r])
    );
  }

  return go(Array.from({ length: n }, (_, i) => i + 1), n, xs);
}

/**
 * (m items chosen from n items, the rest)
 */
function choose(xs: number[]) {
  return (n: number) => (m: number): [number[], number[]][] => {
    if (m === 0) return [[[], xs]];
    if (n === m) return [[xs, []]];

    const first = xs[0];
    const tail = xs.slice(1);
    const choice = choose(tail)(n - 1);

    return [
      ...choice(m - 1).map(([x, y]) => [[first, ...x], y] as [number[], number[]]),
      ...choice(m).map(([x, y]) => [x, [first, ...y]] as [number[], number[]])
    ];
  };
}

// DISPLAY -------------------------------------------------

/**
 * Heading -> x display function -> fx display function ->
 * f -> xs -> tabular string.
 */
const fTable = (s: string) => 
  (xShow: (x: any) => string) => 
    (fxShow: (fx: any) => string) => 
      (f: Function) => 
        (xs: any[]): string => {
          const ys = xs.map(x => xShow(x));
          const w = Math.max(...ys.map(y => y.length));
          return s + '\n' + xs.map((x, i) => 
            ys[i].padStart(w, ' ') + ' -> ' + fxShow(f(x))
          ).join('\n');
        };

// MAIN ----------------------------------------------------
function main() {
  const f = partitions;
  console.log(
    fTable("Tests of the partitions function:")(
      (x) => `\n${f.name}([${x.join(", ")}])`
    )(
      (ps: number[][][]) => '\n\n' + ps.map(
        p => "    [" + p.map(b => "[" + b.join(", ") + "]").join(", ") + "]"
      ).join('\n')
    )(f)([
      [2, 0, 2],
      [1, 1, 1]
    ])
  );
}

main();