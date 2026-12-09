#include <stdio.h>

int main() {
    int array[2]; // Assuming a fixed size for the example
    array[0] = 1;
    array[1] = 3;
    array[0] = 2;
    printf("%d\n", array[0]);
    return 0;
}