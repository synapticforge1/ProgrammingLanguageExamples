#include <stdio.h>
#include <string.h>

int main() {
    char *replacements[][2] = {
        {"ch", "χ"}, {"th", "θ"}, {"ps", "ψ"}, {"ph", "f"}, {"Ch", "Χ"},
        {"Th", "Θ"}, {"Ps", "Ψ"}, {"Ph", "F"}, {"ee", "h"}, {"ck", "κ"}, {"rh", "r"}, {"kh", "χ"},
        {"Kh", "Χ"}, {"oo", "w"}, {"a", "α"}, {"b", "β"}, {"c", "κ"}, {"d", "δ"}, {"e", "ε"},
        {"f", "φ"}, {"g", "γ"}, {"h", "η"}, {"i", "ι"}, {"j", "ι"}, {"k", "κ"}, {"l", "λ"},
        {"m", "μ"}, {"n", "ν"}, {"o", "ο"}, {"p", "π"}, {"q", "κ"}, {"r", "ρ"}, {"s", "σ"},
        {"t", "τ"}, {"u", "υ"}, {"v", "β"}, {"w", "ω"}, {"x", "ξ"}, {"y", "υ"}, {"z", "ζ"},
        {"D", "Δ"}, {"F", "Φ"}, {"G", "Γ"}, {"J", "I"}, {"L", "Λ"}, {"P", "Π"}, {"Q", "Κ"},
        {"R", "Ρ"}, {"S", "Σ"}, {"Y", "U"}, {"W", "Ω"}, {"X", "Ξ"}, {NULL, NULL}
    };
    char english[] = "I was looking at some rhododendrons in my back garden,\n"
                     "dressed in my khaki shorts, when the telephone rang.\n"
                     "As I answered it, I cheerfully glimpsed that the July sun\n"
                     "caused a fragment of black pine wax to ooze on the velvet quilt\n"
                     "laying in my patio.";
    char output[1024] = "";
    char *word = english, *next_word;

    while (*word) {
        int replaced = 0;
        for (int i = 0; replacements[i][0] != NULL; i++) {
            size_t len = strlen(replacements[i][0]);
            if (strncmp(word, replacements[i][0], len) == 0) {
                strcat(output, replacements[i][1]);
                word += len;
                replaced = 1;
                break;
            }
        }
        if (!replaced) {
            strncat(output, word, 1);
            word++;
        }
    }

    // Replace σ at word boundaries with ς
    for (char *p = output; *p; p++) {
        if (*p == 'σ' && (*(p + 1) == ' ' || *(p + 1) == '\0' || *(p + 1) == ',' || *(p + 1) == '.')) {
            *p = 'ς';
        }
    }

    printf("%s\n", output);

    return 0;
}


