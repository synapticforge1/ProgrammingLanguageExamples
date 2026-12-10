// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// SHA-256 comes from GLib's Checksum; one GLib.Thread per first letter.
const string[] HASHES = {
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f"
};

// Tries every password starting with `first`; returns, per hash, the password found (or ""), joined with "|"
// (Vala cannot use an array as a generic type argument of Thread).
string brute(uint8 first) {
    string[] found = new string[HASHES.length];
    for (int i = 0; i < found.length; i++) {
        found[i] = "";
    }
    uint8[] p = { first, 97, 97, 97, 97 };
    for (int b = 97; b <= 122; b++) {
        p[1] = (uint8) b;
        for (int c = 97; c <= 122; c++) {
            p[2] = (uint8) c;
            for (int d = 97; d <= 122; d++) {
                p[3] = (uint8) d;
                for (int e = 97; e <= 122; e++) {
                    p[4] = (uint8) e;
                    string digest = Checksum.compute_for_data(ChecksumType.SHA256, p);
                    for (int i = 0; i < HASHES.length; i++) {
                        if (digest == HASHES[i]) {
                            found[i] = "%c%c%c%c%c".printf(p[0], p[1], p[2], p[3], p[4]);
                        }
                    }
                }
            }
        }
    }
    return string.joinv("|", found);
}

void main() {
    Thread<string>[] threads = new Thread<string>[26];
    for (int a = 0; a < 26; a++) {
        uint8 first = (uint8) (97 + a);
        threads[a] = new Thread<string>("brute", () => { return brute(first); });
    }
    string[,] results = new string[26, HASHES.length];
    for (int a = 0; a < 26; a++) {
        string[] r = threads[a].join().split("|");
        for (int i = 0; i < HASHES.length; i++) {
            results[a, i] = r[i];
        }
    }
    // Print in the task's hash order, not in the order the threads finish.
    for (int i = 0; i < HASHES.length; i++) {
        for (int a = 0; a < 26; a++) {
            if (results[a, i] != "") {
                print("%s => %s\n", results[a, i], HASHES[i]);
            }
        }
    }
}
