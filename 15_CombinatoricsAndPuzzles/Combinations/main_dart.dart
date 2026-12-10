// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void comb(int pool, int need, int chosen, int at) {
  if (pool < need + at) return; // not enough bits left

  if (need == 0) {
    var parts = <int>[];
    for (var i = 0; i < pool; i++) {
      if ((chosen & (1 << i)) != 0) parts.add(i);
    }
    print(parts.join(' '));
    return;
  }
  // if we choose the current item, "or" (|) the bit to mark it so.
  comb(pool, need - 1, chosen | (1 << at), at + 1);
  comb(pool, need, chosen, at + 1); // or don't choose it, go to next
}

void main() {
  comb(5, 3, 0, 0);
}
