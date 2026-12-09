// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function partition(v, left, right, pivotIndex) {
  const pivotValue = v[pivotIndex];
  [v[pivotIndex], v[right]] = [v[right], v[pivotIndex]];
  let store = left;
  for (let i = left; i < right; i++) {
    if (v[i] < pivotValue) {
      [v[store], v[i]] = [v[i], v[store]];
      store++;
    }
  }
  [v[right], v[store]] = [v[store], v[right]];
  return store;
}

// k-th smallest (0-based); the middle pivot keeps the run deterministic
function select(v, k) {
  let left = 0, right = v.length - 1;
  for (;;) {
    if (left === right) return v[left];
    const pn = partition(v, left, right, Math.floor((left + right) / 2));
    const dist = pn - left;
    if (dist === k) return v[pn];
    if (k < dist) right = pn - 1;
    else { k -= dist + 1; left = pn + 1; }
  }
}

const v = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4];
console.log(`[${Array.from({ length: 10 }, (_, i) => select([...v], i)).join(", ")}]`);
