#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define DICTIONARY_SIZE 27

typedef struct {
    char key;
    char *value;
} Code;

Code codes[DICTIONARY_SIZE] = {
    {'a', "AAAAA"}, {'b', "AAAAB"}, {'c', "AAABA"}, {'d', "AAABB"}, {'e', "AABAA"},
    {'f', "AABAB"}, {'g', "AABBA"}, {'h', "AABBB"}, {'i', "ABAAA"}, {'j', "ABAAB"},
    {'k', "ABABA"}, {'l', "ABABB"}, {'m', "ABBAA"}, {'n', "ABBAB"}, {'o', "ABBBA"},
    {'p', "ABBBB"}, {'q', "BAAAA"}, {'r', "BAAAB"}, {'s', "BAABA"}, {'t', "BAABB"},
    {'u', "BABAA"}, {'v', "BABAB"}, {'w', "BABBA"}, {'x', "BABBB"}, {'y', "BBAAA"},
    {'z', "BBAAB"}, {' ', "BBBAA"}
};

char *encode(const char *plainText, const char *message) {
    char *encodedText = malloc(strlen(message) + 1);
    if (!encodedText) return NULL;

    int encodedIndex = 0;
    for (int i = 0; plainText[i] != '\0' && message[i] != '\0'; i++) {
        char lowerChar = tolower(plainText[i]);
        if (lowerChar >= 'a' && lowerChar <= 'z') {
            for (int j = 0; j < DICTIONARY_SIZE; j++) {
                if (codes[j].key == lowerChar) {
                    for (int k = 0; k < 5; k++) {
                        if (codes[j].value[k] == 'A') {
                            encodedText[encodedIndex++] = tolower(message[i]);
                        } else {
                            encodedText[encodedIndex++] = toupper(message[i]);
                        }
                    }
                    break;
                }
            }
        } else {
            for (int k = 0; k < 5; k++) {
                encodedText[encodedIndex++] = message[i];
            }
        }
    }
    encodedText[encodedIndex] = '\0';
    return encodedText;
}

char *decode(const char *message) {
    int length = strlen(message);
    char *decodedText = malloc(length / 5 + 1);
    if (!decodedText) return NULL;

    int decodedIndex = 0;
    for (int i = 0; i < length; i += 5) {
        char quintet[6];
        for (int j = 0; j < 5; j++) {
            quintet[j] = (islower(message[i + j])) ? 'A' : 'B';
        }
        quintet[5] = '\0';

        for (int j = 0; j < DICTIONARY_SIZE; j++) {
            if (strcmp(codes[j].value, quintet) == 0) {
                decodedText[decodedIndex++] = codes[j].key;
                break;
            }
        }
    }
    decodedText[decodedIndex] = '\0';
    return decodedText;
}

int main() {
    const char *plainText = "the quick brown fox jumps over the lazy dog";
    const char *message = "bacon's cipher is a method of steganography created by francis bacon. "
        "this task is to implement a program for encryption and decryption of "
        "plaintext using the simple alphabet of the baconian cipher or some "
        "other kind of representation of this alphabet (make anything signify anything). "
        "the baconian alphabet may optionally be extended to encode all lower "
        "case characters individually and/or adding a few punctuation characters "
        "such as the space.";

    char *cipherText = encode(plainText, message);
    printf("Cipher text ->\n%s\n", cipherText);

    char *decodedText = decode(cipherText);
    printf("\nHidden text ->\n%s\n", decodedText);

    free(cipherText);
    free(decodedText);

    return 0;
}


