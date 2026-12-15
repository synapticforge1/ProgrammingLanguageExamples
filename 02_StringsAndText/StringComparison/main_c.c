// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

#define STREQ(A,B) (0==strcmp((A),(B)))
#define STRNE(A,B) (!STREQ(A,B))
#define STRLT(A,B) (strcmp((A),(B))<0)
#define STRLE(A,B) (strcmp((A),(B))<=0)
#define STRGT(A,B) STRLT(B,A)
#define STRGE(A,B) STRLE(B,A)

static void compare(const char *a, const char *b) {
    printf("\n");
    if (STRLT(a, b)) printf("'%s' is strictly less than '%s'\n", a, b);
    if (STRLE(a, b)) printf("'%s' is less than or equal to '%s'\n", a, b);
    if (STRGT(a, b)) printf("'%s' is strictly greater than '%s'\n", a, b);
    if (STRGE(a, b)) printf("'%s' is greater than or equal to '%s'\n", a, b);
    if (STREQ(a, b)) printf("'%s' is equal to '%s'\n", a, b);
    if (STRNE(a, b)) printf("'%s' is not equal to '%s'\n", a, b);
}

static void compare_int(int a, int b) {
    printf("\n");
    if (a < b)  printf("%d is strictly less than %d\n", a, b);
    if (a <= b) printf("%d is less than or equal to %d\n", a, b);
    if (a > b)  printf("%d is strictly greater than %d\n", a, b);
    if (a >= b) printf("%d is greater than or equal to %d\n", a, b);
    if (a == b) printf("%d is equal to %d\n", a, b);
    if (a != b) printf("%d is not equal to %d\n", a, b);
}

int main(void) {
    compare("YUP", "YUP");
    compare("BALL", "BELL");
    compare("24", "123");
    compare_int(24, 123);
    compare_int(5, 5);
    return 0;
}
