// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Zeckendorf {
    const string[] DIG = { "00", "01", "10" };
    const string[] DIG1 = { "", "1", "10" };

    private int d_val = 0;
    private int d_len = 0;

    public Zeckendorf (string x = "0") {
        int q = 1;
        int i = x.length - 1;
        d_len = i / 2;
        for (; i >= 0; i--) {
            d_val += (x[i] - '0') * q;
            q *= 2;
        }
    }

    private void a (int n) {
        for (int i = n; ; i++) {
            if (d_len < i) d_len = i;
            switch ((d_val >> (i * 2)) & 3) {
            case 0:
            case 1:
                return;
            case 2:
                if (((d_val >> ((i + 1) * 2)) & 1) != 1) return;
                d_val += 1 << (i * 2 + 1);
                return;
            case 3:
                d_val &= ~(3 << (i * 2));
                b ((i + 1) * 2);
                break;
            }
        }
    }

    private void b (int pos) {
        if (pos == 0) {
            inc ();
            return;
        }
        if (((d_val >> pos) & 1) == 0) {
            d_val += 1 << pos;
            a (pos / 2);
            if (pos > 1) a (pos / 2 - 1);
        } else {
            d_val &= ~(1 << pos);
            b (pos + 1);
            b (pos - (pos > 1 ? 2 : 1));
        }
    }

    private void c (int pos) {
        if (((d_val >> pos) & 1) == 1) {
            d_val &= ~(1 << pos);
            return;
        }
        c (pos + 1);
        if (pos > 0) {
            b (pos - 1);
        } else {
            inc ();
        }
    }

    public void inc () {
        d_val++;
        a (0);
    }

    public void plus_assign (Zeckendorf z2) {
        for (int gn = 0; gn < (z2.d_len + 1) * 2; gn++) {
            if (((z2.d_val >> gn) & 1) == 1) b (gn);
        }
    }

    public void minus_assign (Zeckendorf z2) {
        for (int gn = 0; gn < (z2.d_len + 1) * 2; gn++) {
            if (((z2.d_val >> gn) & 1) == 1) c (gn);
        }
        while (d_len > 0 && ((d_val >> (d_len * 2)) & 3) == 0) d_len--;
    }

    public void times_assign (Zeckendorf z2) {
        var na = z2.copy ();
        var nb = z2.copy ();
        var nr = new Zeckendorf ();
        for (int i = 0; i <= (d_len + 1) * 2; i++) {
            if (((d_val >> i) & 1) > 0) nr.plus_assign (nb);
            var nt = nb.copy ();
            nb.plus_assign (na);
            na = nt;
        }
        d_val = nr.d_val;
        d_len = nr.d_len;
    }

    public Zeckendorf copy () {
        var z = new Zeckendorf ();
        z.d_val = d_val;
        z.d_len = d_len;
        return z;
    }

    public string to_string () {
        if (d_val == 0) return "0";
        var sb = new StringBuilder (DIG1[(d_val >> (d_len * 2)) & 3]);
        for (int i = d_len - 1; i >= 0; i--) {
            sb.append (DIG[(d_val >> (i * 2)) & 3]);
        }
        return sb.str;
    }
}

void main () {
    print ("Addition:\n");
    var g = new Zeckendorf ("10");
    foreach (string x in new string[] { "10", "10", "1001", "1000", "10101" }) {
        g.plus_assign (new Zeckendorf (x));
        print ("%s\n", g.to_string ());
    }

    print ("\nSubtraction:\n");
    g = new Zeckendorf ("1000");
    g.minus_assign (new Zeckendorf ("101"));
    print ("%s\n", g.to_string ());
    g = new Zeckendorf ("10101010");
    g.minus_assign (new Zeckendorf ("1010101"));
    print ("%s\n", g.to_string ());

    print ("\nMultiplication:\n");
    g = new Zeckendorf ("1001");
    g.times_assign (new Zeckendorf ("101"));
    print ("%s\n", g.to_string ());
    g = new Zeckendorf ("101010");
    g.plus_assign (new Zeckendorf ("101"));
    print ("%s\n", g.to_string ());
}
