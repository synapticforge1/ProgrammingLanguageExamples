// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

/* C has no built-in associative array: parallel arrays hold the pairs, in insertion order. */
int main(void) {
    const char *keys[] = { "hello", "world", "!" };
    const int values[] = { 13, 31, 71 };
    const int n = 3;

    /* iterating over key-value pairs: */
    for (int i = 0; i < n; i++)
        printf("key = %s, value = %d\n", keys[i], values[i]);

    /* iterating over keys: */
    for (int i = 0; i < n; i++)
        printf("key = %s\n", keys[i]);
    /* (again, as the Python version does with keys()) */
    for (int i = 0; i < n; i++)
        printf("key = %s\n", keys[i]);

    /* iterating over values: */
    for (int i = 0; i < n; i++)
        printf("value = %d\n", values[i]);
    return 0;
}
