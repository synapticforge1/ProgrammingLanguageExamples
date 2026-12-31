// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Narcissistics : Object {
    public int max_len;
    int64[] power;
    int64[] dsum;
    int[] count;
    int len;
    int64[] results;
    int nres;

    public Narcissistics (int max_len) {
        this.max_len = max_len;
        power = new int64[10];
        dsum = new int64[max_len + 1];
        count = new int[10];
        results = new int64[1000];
        len = 0;
        nres = 0;
    }

    void check_perm () {
        int[] out = new int[10];
        string s = dsum[0].to_string ();
        for (int i = 0; i < s.length; i++) {
            int c = (int) s[i] - 48;
            out[c] += 1;
            if (out[c] > count[c]) {
                return;
            }
        }
        if (s.length == len) {
            results[nres] = dsum[0];
            nres++;
        }
    }

    void narc2 (int pos, int start) {
        if (pos == 0) {
            check_perm ();
            return;
        }
        int d = start;
        while (true) {
            dsum[pos - 1] = dsum[pos] + power[d];
            count[d] += 1;
            narc2 (pos - 1, d);
            count[d] -= 1;
            if (d == 0) {
                break;
            }
            d -= 1;
        }
    }

    public void show (int n) {
        len = n;
        nres = 0;
        for (int i = 0; i < 10; i++) {
            int64 p = 1;
            for (int j = 0; j < n; j++) {
                p *= i;
            }
            power[i] = p;
        }
        dsum[n] = 0;
        narc2 (n, 9);
        // insertion sort of the results
        for (int i = 1; i < nres; i++) {
            int64 key = results[i];
            int j = i - 1;
            while (j >= 0 && results[j] > key) {
                results[j + 1] = results[j];
                j--;
            }
            results[j + 1] = key;
        }
        var output = new StringBuilder ("length %d: ".printf (n));
        for (int i = 0; i < nres; i++) {
            output.append (results[i].to_string ());
            output.append (" ");
        }
        print ("%s\n", output.str);
    }
}

void main () {
    var narc = new Narcissistics (8);
    for (int i = 1; i <= narc.max_len; i++) {
        narc.show (i);
    }
}
