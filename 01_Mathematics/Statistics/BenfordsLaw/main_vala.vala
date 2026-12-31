// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no big integer, so the numbers are kept exactly in limbs of 18 decimal digits, lowest limb first.
const uint64 BASE = 1000000000000000000;
const int LIMBS = 12; // 12 * 18 digits; F(1000) has 209

uint64[,] generate_fibonacci (int n) {
    var fib = new uint64[n, LIMBS];
    fib[0, 0] = 1;
    fib[1, 0] = 1;
    for (int i = 2; i < n; i++) {
        uint64 carry = 0;
        for (int k = 0; k < LIMBS; k++) {
            uint64 sum = fib[i - 2, k] + fib[i - 1, k] + carry;
            fib[i, k] = sum % BASE;
            carry = sum / BASE;
        }
    }
    return fib;
}

// the first digit of the highest limb that is not zero
int first_digit (uint64[,] fib, int i) {
    int top = LIMBS - 1;
    while (fib[i, top] == 0) top--;
    return fib[i, top].to_string ()[0] - '0';
}

void main () {
    var numbers = generate_fibonacci (1000);
    int count = numbers.length[0];

    var first_digits = new int[10];
    for (int i = 0; i < count; i++) {
        // Note (Vala 0.56): first_digits[first_digit (numbers, i)]++ would call first_digit twice, so it is called first.
        int digit = first_digit (numbers, i);
        first_digits[digit]++;
    }

    print ("%-12s%-12s%-12s\n", "digit", "actual", "expected");
    for (int i = 1; i < 10; i++) {
        double actual = (double) first_digits[i] / count;
        double expected = Math.log10 (1 + 1.0 / i);
        print ("%-12d%-12.6f%-12.6f\n", i, actual, expected);
    }
}
