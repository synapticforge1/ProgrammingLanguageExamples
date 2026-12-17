// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const partial = (f: (g: (a: number) => number, ...x: number[]) => number[], g: (a: number) => number) =>
  (...x: number[]) => f(g, ...x);

const fs = (f: (a: number) => number, ...x: number[]): number[] => x.map(a => f(a));
const f1 = (a: number): number => a * 2;
const f2 = (a: number): number => a * a;

const fsf1 = partial(fs, f1);
const fsf2 = partial(fs, f2);

const show = (a: number[]): string => "[" + a.join(", ") + "]";
console.log(show(fsf1(1, 2, 3, 4)));
console.log(show(fsf2(1, 2, 3, 4)));
