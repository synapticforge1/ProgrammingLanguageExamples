#include <stdio.h>

int main() {
    const char *array[] = {"foo", "bar", "baz", "biff"};
    size_t array_length = sizeof(array) / sizeof(array[0]);
    printf("the array has %zu elements\n", array_length);
    return 0;
}