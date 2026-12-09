#include <stdio.h>
#include <gmp.h>

int main() {
    mpz_t base, exp1, exp2, result;
    mpz_init_set_ui(base, 5);
    mpz_init_set_ui(exp1, 4);
    mpz_init_set_ui(exp2, 3);
    mpz_init(result);

    // Calculate 4**3**2 first
    mpz_pow_ui(exp1, exp1, 81); // 4**3**2 = 4**81
    // Then calculate 5**4**3**2
    mpz_pow(base, base, exp1);

    // Convert result to string
    char *str = mpz_get_str(NULL, 10, base);

    // Get the length of the result
    size_t len = strlen(str);

    // Print the first 20 and last 20 characters of the result
    printf("5**4**3**2 = %.20s...%s and has %zu digits\n", str, str + len - 20, len);

    // Free memory
    mpz_clear(base);
    mpz_clear(exp1);
    mpz_clear(exp2);
    mpz_clear(result);
    free(str);

    return 0;
}