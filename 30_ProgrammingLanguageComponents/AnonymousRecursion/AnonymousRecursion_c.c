#include <stdio.h>

// Function prototypes
long long actual_fib(long long n);
long long fib(long long n);

long long actual_fib(long long n) {
    if (n < 2) {
        return n;
    } else {
        return actual_fib(n - 1) + actual_fib(n - 2);
    }
}

long long fib(long long n) {
    if (n < 0) {
        return -1; // Using -1 to indicate an invalid input, as C does not have an Option type
    } else {
        return actual_fib(n);
    }
}

int main() {
    printf("Fib(-1) = %lld\n", fib(-1));
    printf("Fib(0) = %lld\n", fib(0));
    printf("Fib(1) = %lld\n", fib(1));
    printf("Fib(2) = %lld\n", fib(2));
    printf("Fib(3) = %lld\n", fib(3));
    printf("Fib(4) = %lld\n", fib(4));
    printf("Fib(5) = %lld\n", fib(5));
    printf("Fib(10) = %lld\n", fib(10));

    return 0;
}


