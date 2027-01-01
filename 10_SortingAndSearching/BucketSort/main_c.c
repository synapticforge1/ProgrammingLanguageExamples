// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
#include <stdio.h>
#include <stdlib.h>

static void insertion_sort(double *bucket, int n) {
    for (int i = 1; i < n; i++) {
        double var = bucket[i];
        int j = i - 1;
        while (j >= 0 && var < bucket[j]) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = var;
    }
}

static void bucket_sort(const double *input, int n, double *output) {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    double max_value = input[0];
    for (int i = 1; i < n; i++)
        if (input[i] > max_value) max_value = input[i];
    double size = max_value / n;

    // Create n empty buckets, each with room for all n values
    double *buckets = malloc((size_t)n * (size_t)n * sizeof *buckets);
    int *counts = calloc((size_t)n, sizeof *counts);
    if (!buckets || !counts) {
        fputs("out of memory\n", stderr);
        exit(1);
    }

    // Put the values into the buckets based on the size
    for (int i = 0; i < n; i++) {
        int j = (int)(input[i] / size);
        if (j == n) j = n - 1;
        buckets[j * n + counts[j]++] = input[i];
    }

    // Sort the values within each bucket
    for (int z = 0; z < n; z++) insertion_sort(buckets + z * n, counts[z]);

    // Join the sorted buckets into a single list
    int k = 0;
    for (int x = 0; x < n; x++)
        for (int i = 0; i < counts[x]; i++) output[k++] = buckets[x * n + i];
    free(counts);
    free(buckets);
}

static void show(const double *numbers, int n) {
    putchar('[');
    for (int i = 0; i < n; i++) printf("%s%.2f", i ? ", " : "", numbers[i]);
    puts("]");
}

static void run(const double *input, int n) {
    double output[16];  // room for the longest list here
    puts("ORIGINAL LIST:");
    show(input, n);
    puts("SORTED LIST:");
    bucket_sort(input, n, output);
    show(output, n);
}

int main(void) {
    // The numbers must be 0 or more, with at least one above 0
    const double first[] = {1.20, 0.22, 0.43, 0.36, 0.39, 0.27};
    const double second[] = {29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7};
    run(first, sizeof first / sizeof first[0]);
    run(second, sizeof second / sizeof second[0]);
    return 0;
}
