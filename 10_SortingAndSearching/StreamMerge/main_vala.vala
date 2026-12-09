// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge: buffer one item per stream, write the smallest, refill from its stream.
void main() {
    string[] a = { "ant", "cat", "emu", "hen" };
    string[] b = { "bee", "cat", "dog", "hen", "owl" };
    string[] c = { "ape", "bat", "dog", "fox", "yak" };
    int[] pos = { 0, 0, 0 };
    int[] len = { a.length, b.length, c.length };

    while (true) {
        int best = -1;
        string best_item = "";
        for (int i = 0; i < 3; i++) {
            if (pos[i] >= len[i]) continue;
            string h = (i == 0) ? a[pos[i]] : (i == 1) ? b[pos[i]] : c[pos[i]];
            if (best < 0 || strcmp(h, best_item) < 0) {
                best = i;
                best_item = h;
            }
        }
        if (best < 0) break;
        print("%s\n", best_item);
        pos[best]++;
    }
}
