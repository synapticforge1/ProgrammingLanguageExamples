// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

// johnson_trotter: the state lives in a class; perms holds n rows of n entries
class Perms {
    public int n;
    public int[] p;
    public int[] q;
    public int[] d;
    public int sign = 1;
    public int count = 0;
    public int[] perms;
    public int[] signs;

    public Perms (int n, int nperm) {
        this.n = n;
        p = new int[n];
        q = new int[n];
        d = new int[n];
        for (int i = 0; i < n; i++) {
            p[i] = i;
            q[i] = i;
            d[i] = -1;
        }
        perms = new int[nperm * n];
        signs = new int[nperm];
    }

    public void permute (int k) {
        if (k >= n) {
            for (int j = 0; j < n; j++) {
                perms[count * n + j] = p[j];
            }
            signs[count] = sign;
            count++;
            sign *= -1;
            return;
        }
        permute (k + 1);
        for (int i = 0; i < k; i++) {
            int idx = q[k] + d[k];
            int z = p[idx];
            p[q[k]] = z;
            p[idx] = k;
            q[z] = q[k];
            q[k] = idx;
            permute (k + 1);
        }
        d[k] *= -1;
    }
}

double determinant (double[,] m, int n) {
    int nperm = 1;
    for (int i = 2; i <= n; i++) {
        nperm *= i;
    }
    var jt = new Perms (n, nperm);
    jt.permute (0);
    double sum = 0.0;
    for (int i = 0; i < jt.count; i++) {
        double prod = 1.0;
        for (int j = 0; j < n; j++) {
            prod *= m[j, jt.perms[i * n + j]];
        }
        sum += jt.signs[i] * prod;
    }
    return sum;
}

double[] cramer (double[,] m, double[] d, int n) {
    double divisor = determinant (m, n);
    var v = new double[n];
    for (int i = 0; i < n; i++) {
        var num = new double[n, n];
        for (int j = 0; j < n; j++) {
            for (int k = 0; k < n; k++) {
                num[j, k] = (k == i) ? d[j] : m[j, k];
            }
        }
        v[i] = determinant (num, n) / divisor;
    }
    return v;
}

void main () {
    double[,] m = {
        { 2.0, -1.0, 5.0, 1.0 },
        { 3.0, 2.0, 2.0, -6.0 },
        { 1.0, 3.0, 3.0, -1.0 },
        { 5.0, -2.0, -3.0, 3.0 }
    };
    double[] d = { -3.0, -32.0, -47.0, 49.0 };
    double[] r = cramer (m, d, 4);
    print ("w = %s, x = %s, y = %s, z = %s\n", fmt (r[0]), fmt (r[1]), fmt (r[2]), fmt (r[3]));
}
