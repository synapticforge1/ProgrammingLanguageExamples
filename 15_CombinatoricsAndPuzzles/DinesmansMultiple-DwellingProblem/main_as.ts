// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const names: string[] = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"];
const items: i32[] = [1, 2, 3, 4, 5];

function abs(x: i32): i32 {
  return x < 0 ? -x : x;
}

function ok(p: i32[]): bool {
  const b = p[0], c = p[1], f = p[2], m = p[3], s = p[4];
  return 5 != b && 1 != c && 1 != f && 5 != f && c < m && 1 < abs(s - f) && 1 < abs(c - f);
}

// Visits the permutations in the same (lexicographic) order as main_ts's generator; true once one passes.
function permute(k: i32): bool {
  if (k == items.length) {
    if (!ok(items)) return false;
    for (let i = 0; i < items.length; i++) console.log(names[i] + " " + items[i].toString());
    return true;
  }
  for (let i = k; i < items.length; i++) {
    // rotate items[i] into position k so the rest stays in order
    const v = items[i];
    for (let j = i; j > k; j--) items[j] = items[j - 1];
    items[k] = v;
    const done = permute(k + 1);
    for (let j = k; j < i; j++) items[j] = items[j + 1];
    items[i] = v;
    if (done) return true;
  }
  return false;
}

if (!permute(0)) console.log("No solution found.");
