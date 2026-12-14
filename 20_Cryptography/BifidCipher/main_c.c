// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

// The Polybius square in row-major layout, n x n letters
const char alphabet_default[] = "ABCDEFGHIKLMNOPQRSTUVWXYZ";
const char alphabet_wiki[] = "BGWKZQPNDSIOAXEFCLUMTHYVR";
const char alphabet_playfire[] = "PLAYFIREXMBCDGHKNOQSTUVWZ";
const char alphabet_alnum[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

// Index of ch in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
int find(char ch, const char* alphabet, int n) {
    if (n == 5 && ch == 'J') {
        ch = 'I';
    }
    for (int j=0; j < n * n; j++) {
        if (ch == alphabet[j]) {
            return j;
        }
    }
    return -1;
}

// Letters that are not in the square (spaces) are ignored.
char* encrypt(const char* msg, const char* alphabet, int n) {
    int len = strlen(msg);
    int* numbers = (int*) malloc(sizeof(int) * len * 2);
    int count = 0;
    for (int i=0; i < len; i++) {
        int index = find(msg[i], alphabet, n);
        if (index >= 0) {
            numbers[count] = index / n;
            numbers[len+count] = index % n;
            count++;
        }
    }
    // the rows were stored from 0, the columns from len: move the columns up behind the rows
    for (int i=0; i < count; i++) {
        numbers[count+i] = numbers[len+i];
    }

    char* result = (char*) malloc(sizeof(char) * (count + 1));
    for (int i=0; i < count; i++) {
        result[i] = alphabet[numbers[i*2] * n + numbers[i*2+1]];
    }
    result[count] = '\0';

    free(numbers);
    return result;
}

char* decrypt(const char* msg, const char* alphabet, int n) {
    int len = strlen(msg);
    int* numbers = (int*) malloc(sizeof(int) * len * 2);
    int count = 0;

    for (int i=0; i < len; i++) {
        int index = find(msg[i], alphabet, n);
        if (index >= 0) {
            numbers[count*2] = index / n;
            numbers[count*2+1] = index % n;
            count++;
        }
    }

    char* result = (char*) malloc(sizeof(char) * (count + 1));
    for (int i=0; i < count; i++) {
        result[i] = alphabet[numbers[i] * n + numbers[count+i]];
    }
    result[count] = '\0';

    free(numbers);
    return result;
}

// Prints the square the way Python's pprint prints a tuple of tuples.
void display(const char* alphabet, int n) {
    for (int r=0; r < n; r++) {
        printf(r == 0 ? "((" : " (");
        for (int c=0; c < n; c++) {
            printf(c > 0 ? ", '%c'" : "'%c'", alphabet[r * n + c]);
        }
        printf(r == n - 1 ? "))\n" : "),\n");
    }
}

void run_test(const char* msg, const char* alphabet, int n) {
    display(alphabet, n);
    printf("Message  : %s\n", msg);
    char* cipher = encrypt(msg, alphabet, n);
    printf("Encrypted: %s\n", cipher);
    char* decrypted = decrypt(cipher, alphabet, n);
    printf("Decrypted: %s\n\n", decrypted);
    free(cipher);
    free(decrypted);
}

int main() {
    char upper[] = "THE INVASION WILL START ON THE FIRST OF JANUARY";
    char no_j[sizeof upper];
    for (int i=0; upper[i] != '\0'; i++) {
        no_j[i] = upper[i] == 'J' ? 'I' : upper[i];
    }
    no_j[sizeof upper - 1] = '\0';

    run_test("ATTACKATDAWN", alphabet_default, 5);
    run_test("FLEEATONCE", alphabet_wiki, 5);
    run_test("FLEEATONCE", alphabet_default, 5);
    run_test(no_j, alphabet_playfire, 5);
    run_test(upper, alphabet_alnum, 6);
    return 0;
}
