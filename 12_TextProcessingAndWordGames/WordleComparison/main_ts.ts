// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// wordle.ts

type Dict<K extends string | number | symbol, V> = Record<K, V>;

// wordleScore :: String -> String -> [number]
const wordleScore = (target: string, guess: string): number[] => {
  const [tally, scoredChars] = mapAccumL(green)([], zip(target.split(""), guess.split("")));
  const [_, finalScores] = mapAccumL(amber)(charCounts(tally.join("")), scoredChars);
  return finalScores;
};

// green :: string[] -> [string, string] -> [string[], [string, number]]
const green = (residue: string[], [t, g]: [string, string]): [string[], [string, number]] =>
  t === g ? [residue, [g, 2]] : [[...residue, t], [g, 0]];

// amber :: Dict<string, number> -> [string, number] -> [Dict<string, number>, number]
const amber = (tally: Dict<string, number>, [c, n]: [string, number]): [Dict<string, number>, number] => {
  if (n === 2) return [tally, 2];
  const count = tally[c] || 0;
  if (count > 0) {
    return [adjust((x: number) => x - 1, c, tally), 1];
  }
  return [tally, 0];
};

// --- GENERIC UTILITIES ---

const adjust = <K extends string, V>(f: (v: V) => V, k: K, dct: Dict<K, V>): Dict<K, V> => ({
  ...dct,
  [k]: k in dct ? f(dct[k]) : undefined,
});

const charCounts = (s: string): Dict<string, number> =>
  s.split("").reduce((a, c) => insertWith((x: number, y: number) => x + y)(c)(1)(a), {} as Dict<string, number>);

const insertWith = <K extends string, V>(f: (v1: V, v2: V) => V) => (k: K) => (x: V) => (dct: Dict<K, V>): Dict<K, V> => ({
  ...dct,
  [k]: k in dct ? f(dct[k], x) : x,
});

const mapAccumL = <A, X, Y>(f: (acc: A, x: X) => [A, Y]) => (acc: A, xs: X[]): [A, Y[]] =>
  xs.reduce(([a, ys], x) => {
    const [nextAcc, y] = f(a, x);
    return [nextAcc, [...ys, y]];
  }, [acc, [] as Y[]]);

const zip = <T, U>(a: T[], b: U[]): [T, U][] => a.map((k, i) => [k, b[i]]);

// --- TEST REPORTING ---

const wordleReport = (target: string, guess: string): string => {
  const scoreName: Dict<number, string> = { 2: "green", 1: "amber", 0: "gray" };
  if (target.length !== 5) return `${target}: Expected 5 character target.`;
  if (guess.length !== 5) return `${guess}: Expected 5 character guess.`;

  const scores = wordleScore(target, guess);
  return `${target} -> ${guess} -> [${scores.join(", ")}] -> ${scores.map(n => scoreName[n]).join(" ")}`;
};

const main = () => {
  const pairs: [string, string][] = [
    ["ALLOW", "LOLLY"], ["CHANT", "LATTE"], ["ROBIN", "ALERT"],
    ["ROBIN", "SONIC"], ["ROBIN", "ROBIN"], ["BULLY", "LOLLY"],
    ["ADAPT", "SÅLÅD"], ["Ukraine", "Ukraíne"], ["BBAAB", "BBBBBAA"],
    ["BBAABBB", "AABBBAA"]
  ];
  console.log("Target -> Guess -> Scores\n");
  pairs.forEach(tg => console.log(wordleReport(...tg)));
};

main();