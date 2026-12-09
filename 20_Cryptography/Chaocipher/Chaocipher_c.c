#include <stdio.h>
#include <string.h>

void do_chao(const char *msg, char *lalpha, char *ralpha, int en, int show);
char *correct_case(const char *string);
void rotate_wheels(char *lalph, char *ralph, char key);
void scramble_wheels(char *lalph, char *ralph);
void permu(char *alp, int num);

int main() {
    char lalpha[] = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
    char ralpha[] = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
    char msg[] = "WELLDONEISBETTERTHANWELLSAID";
    printf("L: %s\n", lalpha);
    printf("R: %s\n", ralpha);
    printf("I: %s\n", msg);
    char *output = correct_case(msg);
    do_chao(output, lalpha, ralpha, 1, 0);
    printf("O: %s\n\n", output);
    do_chao(output, lalpha, ralpha, 1, 1);
    return 0;
}

void do_chao(const char *msg, char *lalpha, char *ralpha, int en, int show) {
    char *out = correct_case(msg);
    if (show) {
        printf("======================================================\n");
        printf("          left:                     right: \n");
        printf("======================================================\n");
        printf("%s %s\n\n", lalpha, ralpha);
    }
    for (int i = 0; msg[i] != '\0'; i++) {
        if (en) {
            rotate_wheels(lalpha, ralpha, msg[i]);
            out[i] = lalpha[0];
        } else {
            rotate_wheels(ralpha, lalpha, msg[i]);
            out[i] = ralpha[0];
        }
        scramble_wheels(lalpha, ralpha);
        if (show) {
            printf("%s %s\n", lalpha, ralpha);
        }
    }
    out[strlen(msg)] = '\0';
}

char *correct_case(const char *string) {
    static char new_string[100]; // Assuming the input won't be longer than 99 characters
    int j = 0;
    for (int i = 0; string[i] != '\0'; i++) {
        if ((string[i] >= 'A' && string[i] <= 'Z') || (string[i] >= 'a' && string[i] <= 'z')) {
            new_string[j++] = string[i] & ~32; // Convert to uppercase
        }
    }
    new_string[j] = '\0';
    return new_string;
}

void rotate_wheels(char *lalph, char *ralph, char key) {
    char *ptr = strchr(ralph, key);
    int newin = ptr - ralph;
    permu(lalph, newin);
    permu(ralph, newin);
}

void scramble_wheels(char *lalph, char *ralph) {
    char temp;
    
    // Scramble left wheel
    temp = lalph[1];
    memmove(&lalph[2], &lalph[1], 13); // Move 13 characters from index 1 to index 2
    lalph[14] = temp;
    
    // Scramble right wheel
    temp = ralph[0];
    memmove(&ralph[1], &ralph[0], 14); // Move 14 characters from index 0 to index 1
    ralph[15] = ralph[3];
    memmove(&ralph[3], &ralph[4], 11); // Move 11 characters from index 4 to index 3
    ralph[0] = temp;
}

void permu(char *alp, int num) {
    int len = strlen(alp);
    char temp[100]; // Assuming the alphabet won't be longer than 99 characters
    strncpy(temp, alp, num);
    for (int i = 0; i < num; i++) {
        alp[i] = alp[len - num + i];
    }
    for (int i = 0; i < num; i++) {
        alp[num + i] = temp[i];
    }
}