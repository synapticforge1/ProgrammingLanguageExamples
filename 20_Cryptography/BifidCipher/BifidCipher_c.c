#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

typedef char **Square;

Square polybius_square(const char *alphabet) {
    int size = (int)ceil(sqrt(strlen(alphabet)));
    Square square = malloc(size * sizeof(char*));
    for (int i = 0; i < size; i++) {
        square[i] = malloc(size * sizeof(char));
        for (int j = 0; j < size; j++) {
            int index = i * size + j;
            if (index < strlen(alphabet)) {
                square[i][j] = alphabet[index];
            } else {
                square[i][j] = '\0';
            }
        }
    }
    return square;
}

void polybius_map(Square square, int size, int map[26][2]) {
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            if (square[i][j] != '\0') {
                map[square[i][j] - 'A'][0] = i + 1;
                map[square[i][j] - 'A'][1] = j + 1;
            }
        }
    }
}

char *encrypt(const char *message, Square square, int size) {
    int map[26][2] = {0};
    polybius_map(square, size, map);
    char *encrypted = malloc((strlen(message) * 2 + 1) * sizeof(char));
    int k = 0;
    for (int i = 0; message[i] != '\0'; i++) {
        if (message[i] >= 'A' && message[i] <= 'Z') {
            encrypted[k++] = square[map[message[i] - 'A'][0] - 1][map[message[i] - 'A'][1] - 1];
        }
    }
    encrypted[k] = '\0';
    return encrypted;
}

char *decrypt(const char *message, Square square, int size) {
    int map[26][2] = {0};
    polybius_map(square, size, map);
    char *decrypted = malloc((strlen(message) / 2 + 1) * sizeof(char));
    int k = 0;
    for (int i = 0; message[i] != '\0' && message[i+1] != '\0'; i += 2) {
        decrypted[k++] = square[message[i] - '1'][message[i+1] - '1'];
    }
    decrypted[k] = '\0';
    return decrypted;
}

char *normalize(const char *message) {
    char *normalized = malloc((strlen(message) + 1) * sizeof(char));
    int k = 0;
    for (int i = 0; message[i] != '\0'; i++) {
        if (message[i] >= 'a' && message[i] <= 'z') {
            normalized[k++] = message[i] - 'a' + 'A';
        } else if (message[i] >= 'A' && message[i] <= 'Z') {
            normalized[k++] = message[i];
        }
        if (normalized[k - 1] == 'J') {
            normalized[k - 1] = 'I';
        }
    }
    normalized[k] = '\0';
    return normalized;
}

void free_square(Square square, int size) {
    for (int i = 0; i < size; i++) {
        free(square[i]);
    }
    free(square);
}

int main() {
    const char *typical_alphabet = "ABCDEFGHIKLMNOPQRSTUVWXYZ";
    const char *example_alphabet = "BGWKZQPNDSIOAXEFCLUMTHYVR";
    Square typical_square = polybius_square(typical_alphabet);
    Square example_square = polybius_square(example_alphabet);
    int size = (int)ceil(sqrt(strlen(typical_alphabet)));

    const char *messages[] = {
        "ATTACKATDAWN",
        "FLEEATONCE",
        "FLEEATONCE",
        normalize("The invasion will start on the first of January"),
        "THE INVASION WILL START ON THE FIRST OF JANUARY"
    };

    Square squares[] = {
        typical_square,
        example_square,
        typical_square,
        polybius_square("PLAYFIREXMBCDGHKNOQSTUVWZ"),
        polybius_square("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
    };

    for (int i = 0; i < 5; i++) {
        char *encrypted = encrypt(messages[i], squares[i], size);
        char *decrypted = decrypt(encrypted, squares[i], size);
        printf("Message  : %s\n", messages[i]);
        printf("Encrypted: %s\n", encrypted);
        printf("Decrypted: %s\n\n", decrypted);
        free(encrypted);
        free(decrypted);
    }

    free_square(typical_square, size);
    free_square(example_square, size);
    return 0;
}


