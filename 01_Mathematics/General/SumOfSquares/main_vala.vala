// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int squared_sum(int[] l) {
    int sum = 0;
    foreach (int x in l) sum += x * x;
    return sum;
}

void main() {
    int[] list = {1, 2, 3, 4, 5};
    int[] empty = {};
    print("%d\n", squared_sum(list));
    print("%d\n", squared_sum(list));
    print("%d\n", squared_sum(list));
    print("%d\n", squared_sum(empty));
}
