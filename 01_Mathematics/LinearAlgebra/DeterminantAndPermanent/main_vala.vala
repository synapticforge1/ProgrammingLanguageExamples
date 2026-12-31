// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The permutations and their signs are stored flat (n! rows of n); whole-number results print with %.1f, as Python prints these floats.
class Perms {
    public int n;
    public int[] p;  // permutation
    public int[] q;  // inverse permutation
    public int[] d;  // direction = 1 or -1
    public int sign = 1;
    public int[] perms;
    public int[] signs;
    public int count = 0;

    public Perms (int n) {
        this.n = n;
        int fact = 1;
        for (int i = 2; i <= n; i++) fact *= i;
        p = new int[n];
        q = new int[n];
        d = new int[n];
        for (int i = 0; i < n; i++) {
            p[i] = i;
            q[i] = i;
            d[i] = -1;
        }
        perms = new int[fact * n];
        signs = new int[fact];
        permute (0);
    }

    void permute (int k) {
        if (k >= n) {
            for (int i = 0; i < n; i++) perms[count * n + i] = p[i];
            signs[count] = sign;
            count++;
            sign *= -1;
            return;
        }
        permute (k + 1);
        for (int i = 0; i < k; i++) {
            int z = p[q[k] + d[k]];
            p[q[k]] = z;
            p[q[k] + d[k]] = k;
            q[z] = q[k];
            q[k] += d[k];
            permute (k + 1);
        }
        d[k] *= -1;
    }
}

double determinant (double[,] m, int n) {
    var t = new Perms (n);
    double sum = 0.0;
    for (int i = 0; i < t.count; i++) {
        double prod = 1.0;
        for (int j = 0; j < n; j++) prod *= m[j, t.perms[i * n + j]];
        sum += t.signs[i] * prod;
    }
    return sum;
}

double permanent (double[,] m, int n) {
    var t = new Perms (n);
    double sum = 0.0;
    for (int i = 0; i < t.count; i++) {
        double prod = 1.0;
        for (int j = 0; j < n; j++) prod *= m[j, t.perms[i * n + j]];
        sum += prod;
    }
    return sum;
}

void show (double[,] m, int n) {
    print ("m%d -> \n", n);
    print ("  determinant = %.1f\n", determinant (m, n));
    print ("  permanent   = %.1f\n\n", permanent (m, n));
}

void main () {
    show ({ { 1.0 } }, 1);
    show ({ { 1.0, 2.0 }, { 3.0, 4.0 } }, 2);
    show ({ { 2.0, 9.0, 4.0 }, { 7.0, 5.0, 3.0 }, { 6.0, 1.0, 8.0 } }, 3);
    show ({ { 1.0, 2.0, 3.0, 4.0 }, { 4.0, 5.0, 6.0, 7.0 }, { 7.0, 8.0, 9.0, 10.0 }, { 10.0, 11.0, 12.0, 13.0 } }, 4);
}
