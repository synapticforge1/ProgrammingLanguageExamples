/* Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#define TRUE 1
#define FALSE 0

typedef int bool;
typedef enum { ENCRYPT, DECRYPT } cmode;

const char *l_alphabet = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
const char *r_alphabet = "PTLNBQDEOYSFAVZKGJRIHWXUMC";

void chao(const char *in, char *out, cmode mode, bool show_steps) {
    int i, j, index;
    char store;
    size_t len = strlen(in);
    char left[27], right[27], temp[27];
    strcpy(left, l_alphabet);
    strcpy(right, r_alphabet);
    temp[26] = '\0';
    out[len] = '\0';

    if (show_steps) {
        printf("======================================================\n");
        printf("          left:                     right: \n");
        printf("======================================================\n");
        printf("%s %s\n\n", left, right);
    }
    for (i = 0; i < len; ++i ) {
        if (mode == ENCRYPT) {
            index = strchr(right, in[i]) - right;
            out[i] = left[index];
        }
        else {
            index = strchr(left, in[i]) - left;
            out[i] = right[index];
        }

        /* permute left */

        for (j = index; j < 26; ++j) temp[j - index] = left[j];
        for (j = 0; j < index; ++j) temp[26 - index + j] = left[j];
        store = temp[1];
        for (j = 2; j < 14; ++j) temp[j - 1] = temp[j];
        temp[13] = store;
        strcpy(left, temp);

        /* permute right */

        for (j = index; j < 26; ++j) temp[j - index] = right[j];
        for (j = 0; j < index; ++j) temp[26 - index + j] = right[j];
        store = temp[0];
        for (j = 1; j < 26; ++j) temp[j - 1] = temp[j];
        temp[25] = store;
        store = temp[2];
        for (j = 3; j < 14; ++j) temp[j - 1] = temp[j];
        temp[13] = store;
        strcpy(right, temp);

        if (show_steps) printf("%s %s\n", left, right);
    }
}

int main() {
    const char *plain_text = "WELLDONEISBETTERTHANWELLSAID";
    char *cipher_text = malloc(strlen(plain_text) + 1);
    char *plain_text2 = malloc(strlen(plain_text) + 1);
    printf("L: %s\n", l_alphabet);
    printf("R: %s\n", r_alphabet);
    printf("I: %s\n", plain_text);
    chao(plain_text, cipher_text, ENCRYPT, FALSE);
    printf("O: %s\n\n", cipher_text);
    chao(plain_text, cipher_text, ENCRYPT, TRUE);
    chao(cipher_text, plain_text2, DECRYPT, FALSE);
    printf("\nD: %s\n", plain_text2);
    free(cipher_text);
    free(plain_text2);
    return 0;
}
