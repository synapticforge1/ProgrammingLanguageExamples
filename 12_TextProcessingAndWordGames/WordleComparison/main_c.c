// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

// Decode a UTF-8 string into code points; returns the count.
int decode(const char *s, unsigned *cp) {
    int n = 0;
    while (*s) {
        unsigned char c = (unsigned char)*s;
        int extra = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
        unsigned v = extra == 0 ? c : c & (0x3F >> extra);
        s++;
        while (extra-- > 0) v = (v << 6) | ((unsigned char)*s++ & 0x3F);
        cp[n++] = v;
    }
    return n;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
void wordle(const unsigned *answer, const unsigned *guess, int n, int *result) {
    unsigned answer2[64];
    int i, j;
    memcpy(answer2, answer, n * sizeof(unsigned));
    for (i = 0; i < n; ++i) {
        result[i] = 0;
        if (guess[i] == answer2[i]) {
            answer2[i] = 0;
            result[i] = 2;
        }
    }
    for (i = 0; i < n; ++i) {
        if (result[i] == 2) continue;
        for (j = 0; j < n; ++j) {
            if (answer2[j] == guess[i]) {
                answer2[j] = 0;
                result[i] = 1;
                break;
            }
        }
    }
}

int main() {
    int i, j;
    const char *names[3] = {"gray", "amber", "green"};
    const char *pairs[10][2] = {
        {"ALLOW", "LOLLY"},
        {"CHANT", "LATTE"},
        {"ROBIN", "ALERT"},
        {"ROBIN", "SONIC"},
        {"ROBIN", "ROBIN"},
        {"BULLY", "LOLLY"},
        {"ADAPT", "S\xC3\x85L\xC3\x85\x44"},
        {"Ukraine", "Ukra\xC3\xADne"},
        {"BBAAB", "BBBBBAA"},
        {"BBAABBB", "AABBBAA"}
    };
    printf("Target -> Guess -> Scores\n\n");
    for (i = 0; i < 10; ++i) {
        unsigned a[64], g[64];
        int res[64];
        int na = decode(pairs[i][0], a), ng = decode(pairs[i][1], g);
        if (na != 5) {
            printf("%s: Expected 5 character target.\n", pairs[i][0]);
        } else if (ng != 5) {
            printf("%s: Expected 5 character guess.\n", pairs[i][1]);
        } else {
            wordle(a, g, 5, res);
            printf("%s -> %s -> [", pairs[i][0], pairs[i][1]);
            for (j = 0; j < 5; ++j) printf(j ? ", %d" : "%d", res[j]);
            printf("] ->");
            for (j = 0; j < 5; ++j) printf(" %s", names[res[j]]);
            printf("\n");
        }
    }
    return 0;
}
