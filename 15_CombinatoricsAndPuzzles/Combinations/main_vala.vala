// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void comb(int pool, int need, uint64 chosen, int at) {
    if (pool < need + at) return; // not enough bits left
    if (need == 0) {
        var sb = new StringBuilder();
        for (int i = 0; i < pool; i++) {
            if ((chosen & ((uint64) 1 << i)) != 0) {
                if (sb.len > 0) sb.append_c(' ');
                sb.append(i.to_string());
            }
        }
        print("%s\n", sb.str);
        return;
    }
    // if we choose the current item, "or" (|) the bit to mark it so.
    comb(pool, need - 1, chosen | ((uint64) 1 << at), at + 1);
    comb(pool, need, chosen, at + 1); // or don't choose it, go to next
}

void main() {
    comb(5, 3, 0, 0);
}
