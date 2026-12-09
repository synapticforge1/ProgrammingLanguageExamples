#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void concatenate_arrays(const int *x, size_t x_size, const int *y, size_t y_size, int **result, size_t *result_size) {
    *result_size = x_size + y_size;
    *result = (int *)malloc(*result_size * sizeof(int));
    if (*result == NULL) {
        perror("Memory allocation failed");
        exit(EXIT_FAILURE);
    }
    memcpy(*result, x, x_size * sizeof(int));
    memcpy(*result + x_size, y, y_size * sizeof(int));
}

int main() {
    int a_vec[] = {1, 2, 3, 4, 5};
    int b_vec[5];
    for (int i = 0; i < 5; ++i) {
        b_vec[i] = 6;
    }
    int *c_vec = NULL;
    size_t c_vec_size = 0;
    
    concatenate_arrays(a_vec, sizeof(a_vec) / sizeof(a_vec[0]), b_vec, sizeof(b_vec) / sizeof(b_vec[0]), &c_vec, &c_vec_size);
    
    printf("[");
    for (size_t i = 0; i < sizeof(a_vec) / sizeof(a_vec[0]); ++i) {
        printf("%d", a_vec[i]);
        if (i < sizeof(a_vec) / sizeof(a_vec[0]) - 1) printf(", ");
    }
    printf("] ~ [");
    for (size_t i = 0; i < sizeof(b_vec) / sizeof(b_vec[0]); ++i) {
        printf("%d", b_vec[i]);
        if (i < sizeof(b_vec) / sizeof(b_vec[0]) - 1) printf(", ");
    }
    printf("] => [");
    for (size_t i = 0; i < c_vec_size; ++i) {
        printf("%d", c_vec[i]);
        if (i < c_vec_size - 1) printf(", ");
    }
    printf("]\n");
    
    free(c_vec);
    
    return 0;
}