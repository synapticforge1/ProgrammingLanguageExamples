// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

#define MAXLEN 16
#define MAXPARTS 1024

int next_perm(int size, int * nums)
{
        int *l, *k, tmp;

        for (k = nums + size - 2; k >= nums && k[0] >= k[1]; k--) {};
        if (k < nums) return 0;

        for (l = nums + size - 1; *l <= *k; l--) {};
        tmp = *k; *k = *l; *l = tmp;

        for (l = nums + size - 1, k++; k < l; k++, l--) {
                tmp = *k; *k = *l; *l = tmp;
        }

        return 1;
}

static int total_len;

// the numbers of each block in turn: blocks are sorted, so this orders partitions as the task lists them
static int cmp_keys(const void * a, const void * b)
{
        const int *p = a, *q = b;
        int i;

        for (i = 0; i < total_len; i++)
                if (p[i] != q[i]) return p[i] < q[i] ? -1 : 1;
        return 0;
}

void make_part(int n, int * sizes)
{
        int x[1024], i, j, k, *ptr, len = 0, count = 0;
        static int keys[MAXPARTS][MAXLEN];

        printf("\npartitions([");
        for (i = 0; i < n; i++)
                printf("%s%d", i ? ", " : "", sizes[i]);
        printf("]) -> \n\n");

        for (ptr = x, i = 0; i < n; i++)
                for (j = 0, len += sizes[i]; j < sizes[i]; j++, *(ptr++) = i);
        total_len = len;

        do {
                for (k = 0, i = 0; i < n; i++)
                        for (j = 0; j < len; j++)
                                if (x[j] == i) keys[count][k++] = j + 1;
                count++;
        } while (next_perm(len, x));

        qsort(keys, count, sizeof keys[0], cmp_keys);

        for (k = 0; k < count; k++) {
                int pos = 0;
                printf("    [");
                for (i = 0; i < n; i++) {
                        printf("%s[", i ? ", " : "");
                        for (j = 0; j < sizes[i]; j++)
                                printf("%s%d", j ? ", " : "", keys[k][pos++]);
                        printf("]");
                }
                printf("]\n");
        }
}

int main()
{
        int s1[] = {2, 0, 2};
        int s2[] = {1, 1, 1};

        printf("Tests of the partitions function:\n");
        make_part(3, s1);
        make_part(3, s2);

        return 0;
}
