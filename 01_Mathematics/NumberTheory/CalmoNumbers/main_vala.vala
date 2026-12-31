// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int LIMIT = 1000;

bool is_prime(int n) {
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    if (n % 3 == 0) return n == 3;
    int d = 5;
    while (d * d <= n) {
        if (n % d == 0) return false;
        d += 2;
        if (n % d == 0) return false;
        d += 4;
    }
    return true;
}

int[] eligible_divisors(int n) {
    int[] divs = {};
    if (n < 1) return divs;
    int k = (n % 2 != 0) ? 2 : 1;
    for (int i = k + 1; i * i <= n; i += k) {
        if (n % i == 0) {
            divs += i;
            int j = n / i;
            if (j != i) divs += j;
        }
    }
    // insertion sort
    for (int a = 1; a < divs.length; a++) {
        int v = divs[a];
        int b = a - 1;
        while (b >= 0 && divs[b] > v) {
            divs[b + 1] = divs[b];
            b--;
        }
        divs[b + 1] = v;
    }
    return divs;
}

string join(int[] values) {
    var sb = new StringBuilder();
    for (int i = 0; i < values.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append_printf("%d", values[i]);
    }
    return sb.str;
}

void main() {
    print("Calmo numbers under 1,000:\n");
    print("Number  Eligible divisors           Partial sums\n");
    print("------------------------------------------------\n");
    for (int i = 2; i < LIMIT; ++i) {
        int[] ed = eligible_divisors(i);
        if (ed.length == 0 || ed.length % 3 != 0) continue;
        bool is_calmo = true;
        int[] ps = {};
        for (int j = 0; j < ed.length; j += 3) {
            int sum = ed[j] + ed[j + 1] + ed[j + 2];
            if (!is_prime(sum)) {
                is_calmo = false;
                break;
            }
            ps += sum;
        }
        if (is_calmo) {
            print("%3d     [%s]  \t[%s]\n", i, join(ed), join(ps));
        }
    }
}
