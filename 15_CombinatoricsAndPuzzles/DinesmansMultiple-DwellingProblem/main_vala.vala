// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string[] NAMES = { "Baker", "Cooper", "Fletcher", "Miller", "Smith" };

bool ok (int[] p) {
    int b = p[0], c = p[1], f = p[2], m = p[3], s = p[4];
    return b != 5 && c != 1 && f != 1 && f != 5 && c < m && (s - f).abs () > 1 && (c - f).abs () > 1;
}

// Tries every unused floor for position k onwards; true at the first arrangement that satisfies ok().
bool search (int[] p, bool[] used, int k) {
    if (k == 5) {
        return ok (p);
    }
    for (int floor = 1; floor <= 5; floor++) {
        if (used[floor]) {
            continue;
        }
        used[floor] = true;
        p[k] = floor;
        if (search (p, used, k + 1)) {
            return true;
        }
        used[floor] = false;
    }
    return false;
}

void main () {
    int[] p = new int[5];
    bool[] used = new bool[6];
    if (search (p, used, 0)) {
        for (int i = 0; i < 5; i++) {
            print ("%s %d\n", NAMES[i], p[i]);
        }
    } else {
        print ("No solution found.\n");
    }
}
