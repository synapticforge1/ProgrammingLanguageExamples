// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *SUFFIXES[] = {"", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"};

/* digits < 0 means "not given"; base 0 means "not given" (10) */
static void suffize(const char *input, int digits, int base, char *out) {
    char buf[128];
    int n = 0;
    for (const char *p = input; *p; p++)
        if (*p != ',' && *p != ' ') buf[n++] = *p;
    buf[n] = 0;
    char sign[2] = {0, 0};
    const char *rest = buf;
    if (buf[0] == '+' || buf[0] == '-') { sign[0] = buf[0]; rest = buf + 1; }
    double num = fabs(strtod(rest, NULL));
    if (base == 0) base = 10;
    int exponent_distance = base == 2 ? 10 : 3;
    int suffix_index = 0;
    if (base == 10 && num >= 1e100) {
        suffix_index = 13;
        num /= 1e100;
    } else if (num > 1) {
        double magnitude = floor(log(num) / log((double)base));
        suffix_index = (int)floor(magnitude / exponent_distance);
        if (suffix_index > 12) suffix_index = 12;
        num /= pow((double)base, exponent_distance * suffix_index);
    }
    char num_str[64];
    if (digits >= 0) {
        snprintf(num_str, sizeof num_str, "%.*f", digits, num);
    } else {
        snprintf(num_str, sizeof num_str, "%.3f", num);
        int e = (int)strlen(num_str);
        while (e > 0 && num_str[e - 1] == '0') num_str[--e] = 0;
        while (e > 0 && num_str[e - 1] == '.') num_str[--e] = 0;
    }
    sprintf(out, "%s%s%s%s", sign, num_str, SUFFIXES[suffix_index], base == 2 ? "i" : "");
}

typedef struct { const char *num; int digits; int base; } Test;

int main(void) {
    Test tests[] = {
        {"87,654,321", -1, 0},
        {"-998,877,665,544,332,211,000", 3, 0},
        {"+112,233", 0, 0},
        {"16,777,216", 1, 0},
        {"456,789,100,000,000", 2, 0},
        {"456,789,100,000,000", 2, 10},
        {"456,789,100,000,000", 5, 2},
        {"456,789,100,000.000e+00", 0, 10},
        {"+16777216", -1, 2},
        {"1.2e101", -1, 0},
    };
    for (int i = 0; i < (int)(sizeof tests / sizeof tests[0]); i++) {
        char result[160], label[160];
        suffize(tests[i].num, tests[i].digits, tests[i].base, result);
        strcpy(label, tests[i].num);
        if (tests[i].digits >= 0 || tests[i].base != 0) {
            if (tests[i].digits >= 0) sprintf(label + strlen(label), " %d", tests[i].digits);
            else strcat(label, " None");
        }
        if (tests[i].base != 0) sprintf(label + strlen(label), " %d", tests[i].base);
        printf("%s : %s\n", label, result);
    }
    return 0;
}
