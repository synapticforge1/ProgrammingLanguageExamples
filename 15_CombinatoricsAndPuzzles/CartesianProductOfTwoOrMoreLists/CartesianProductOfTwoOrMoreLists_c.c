#include <stdio.h>
#include <stdlib.h>

typedef struct {
    unsigned int **data;
    size_t size;
    size_t *sub_sizes;
} VecVecU32;

typedef struct {
    unsigned int *data;
    size_t size;
} VecU32;

VecVecU32 cartesian_product(const VecVecU32 *lists) {
    VecVecU32 res;
    res.data = NULL;
    res.size = 0;
    res.sub_sizes = NULL;

    if (lists->size > 0) {
        const VecU32 *first_list = (VecU32 *)&lists->data[0];
        res.size = first_list->size;
        res.data = (unsigned int **)malloc(res.size * sizeof(unsigned int *));
        res.sub_sizes = (size_t *)malloc(res.size * sizeof(size_t));

        for (size_t i = 0; i < res.size; ++i) {
            res.data[i] = (unsigned int *)malloc(sizeof(unsigned int));
            res.data[i][0] = first_list->data[i];
            res.sub_sizes[i] = 1;
        }
    }

    for (size_t i = 1; i < lists->size; ++i) {
        const VecU32 *l = (VecU32 *)&lists->data[i];
        size_t tmp_size = 0;
        unsigned int **tmp_data = NULL;
        size_t *tmp_sub_sizes = NULL;

        for (size_t j = 0; j < res.size; ++j) {
            for (size_t k = 0; k < l->size; ++k) {
                tmp_data = (unsigned int **)realloc(tmp_data, (tmp_size + 1) * sizeof(unsigned int *));
                tmp_sub_sizes = (size_t *)realloc(tmp_sub_sizes, (tmp_size + 1) * sizeof(size_t));
                tmp_data[tmp_size] = (unsigned int *)malloc((res.sub_sizes[j] + 1) * sizeof(unsigned int));
                for (size_t m = 0; m < res.sub_sizes[j]; ++m) {
                    tmp_data[tmp_size][m] = res.data[j][m];
                }
                tmp_data[tmp_size][res.sub_sizes[j]] = l->data[k];
                tmp_sub_sizes[tmp_size] = res.sub_sizes[j] + 1;
                ++tmp_size;
            }
        }

        for (size_t j = 0; j < res.size; ++j) {
            free(res.data[j]);
        }
        free(res.data);
        free(res.sub_sizes);

        res.data = tmp_data;
        res.size = tmp_size;
        res.sub_sizes = tmp_sub_sizes;
    }

    return res;
}

void free_vecvecu32(VecVecU32 *vecvec) {
    for (size_t i = 0; i < vecvec->size; ++i) {
        free(vecvec->data[i]);
    }
    free(vecvec->data);
    free(vecvec->sub_sizes);
}

int main() {
    VecVecU32 cases[] = {
        (VecVecU32){(unsigned int *[]){(unsigned int []){1, 2}, (unsigned int []){3, 4}}, 2, (size_t []){2, 2}},
        (VecVecU32){(unsigned int *[]){(unsigned int []){3, 4}, (unsigned int []){1, 2}}, 2, (size_t []){2, 2}},
        // Add more cases as needed
    };
    size_t num_cases = sizeof(cases) / sizeof(cases[0]);

    for (size_t i = 0; i < num_cases; ++i) {
        VecVecU32 result = cartesian_product(&cases[i]);
        // Print the result
        for (size_t j = 0; j < result.size; ++j) {
            for (size_t k = 0; k < result.sub_sizes[j]; ++k) {
                printf("%u ", result.data[j][k]);
            }
            printf("\n");
        }
        free_vecvecu32(&result);
    }

    return 0;
}