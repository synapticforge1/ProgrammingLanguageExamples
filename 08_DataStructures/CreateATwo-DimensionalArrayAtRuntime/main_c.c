// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    int user1 = 4, user2 = 5;  // rows, columns (fixed instead of read with scanf)
    int *a1, **array, row, col;

    a1 = malloc(user1 * user2 * sizeof(int));
    array = malloc(user1 * sizeof(int *));
    for (row = 0; row < user1; row++) array[row] = a1 + row * user2;

    for (row = 0; row < user1; row++)
        for (col = 0; col < user2; col++)
            array[row][col] = 1 + row + col;

    for (row = 0; row < user1; row++) {
        printf("[ ");
        for (col = 0; col < user2; col++)
            printf(col ? ", %d" : "%d", array[row][col]);
        printf(" ]\n");
    }

    free(array);
    free(a1);
    return 0;
}
