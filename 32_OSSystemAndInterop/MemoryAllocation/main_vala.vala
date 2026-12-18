// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala arrays are heap allocated and reference counted; a fixed-size local array lives on the stack.
int sum(int[] a, int n) {
    int s = 0;
    for (int i = 0; i < n; i++) s += a[i];
    return s;
}

void main() {
    int[] ints = new int[10];
    for (int i = 0; i < 10; i++) ints[i] = i * i;
    print("heap: 10 ints filled with i*i, sum = %d\n", sum(ints, 10));

    ints.resize(11); // like realloc
    ints[10] = 100;
    print("heap: grown to 11 ints, last = %d, sum = %d\n", ints[10], sum(ints, 11));

    int[] zeroed = new int[10]; // zero-filled
    print("heap: zeroed 10 ints, sum = %d\n", sum(zeroed, 10));

    int onstack[10]; // stack
    int s = 0;
    for (int i = 0; i < 10; i++) { onstack[i] = i * 3; s += onstack[i]; }
    print("stack: 10 ints filled with i*3, sum = %d\n", s);

    ints = null;
    zeroed = null; // the arrays are freed here
    print("released\n");
}
