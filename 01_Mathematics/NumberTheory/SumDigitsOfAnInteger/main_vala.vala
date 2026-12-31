// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int sum_digits (int64 num, int radix) {
    uint64 n = (uint64) (num < 0 ? -num : num);
    uint64 b = (uint64) radix;
    uint64 sum = 0;
    while (n >= b) {
        sum += n % b;
        n /= b;
    }
    return (int) (sum + n);
}

void main () {
    print ("%d\n", sum_digits (1, 10));
    print ("%d\n", sum_digits (12345, 10));
    print ("%d\n", sum_digits (-123045, 10));
    print ("%d\n", sum_digits (0xfe, 16));
    print ("%d\n", sum_digits (0xf0e, 16));
}
