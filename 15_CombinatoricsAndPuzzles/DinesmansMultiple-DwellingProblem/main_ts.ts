// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const names: string[] = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"];

function* permutations(items: number[]): Generator<number[]> {
  if (items.length <= 1) {
    yield items;
    return;
  }
  for (let i = 0; i < items.length; i++) {
    const rest = [...items.slice(0, i), ...items.slice(i + 1)];
    for (const p of permutations(rest)) yield [items[i], ...p];
  }
}

let found = false;
for (const [b, c, f, m, s] of permutations([1, 2, 3, 4, 5])) {
  if (5 != b && 1 != c && 1 != f && 5 != f && c < m && 1 < Math.abs(s - f) && 1 < Math.abs(c - f)) {
    [b, c, f, m, s].forEach((floor, i) => console.log(`${names[i]} ${floor}`));
    found = true;
    break;
  }
}
if (!found) console.log("No solution found.");
