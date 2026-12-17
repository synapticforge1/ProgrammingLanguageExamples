// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

/* func: our one and only data type; it holds either a pointer to
   a function call, or an integer.  Also carry a func pointer to
   a potential parameter, to simulate closure                   */
typedef struct func_t *func;
typedef struct func_t {
        func (*fn) (func, func);
        func _;
        long long num;
} func_t;

func new(func(*f)(func, func), func _) {
        func x = malloc(sizeof(func_t));
        x->fn = f;
        x->_ = _;       /* closure, sort of */
        x->num = 0;
        return x;
}

func call(func f, func n) {
        return f->fn(f, n);
}

func Y(func(*f)(func, func)) {
        func g = new(f, 0);
        g->_ = g;
        return g;
}

func num(long long n) {
        func x = new(0, 0);
        x->num = n;
        return x;
}


func fac(func self, func n) {
        long long nn = n->num;
        return nn > 1   ? num(nn * call(self->_, num(nn - 1))->num)
                        : num(1);
}

func fib(func self, func n) {
        long long nn = n->num;
        return nn > 2
                ? num(  call(self->_, num(nn - 1))->num +
                        call(self->_, num(nn - 2))->num )
                : num(1);
}

void show(func n, int first) { printf("%s%lld", first ? "" : "  ", n->num); }

int main() {
        int i;
        func f = Y(fac);
        printf("Factorial(1..10)   : ");
        for (i = 1; i <= 10; i++)
                show( call(f, num(i)), i == 1 );
        printf("\n");

        f = Y(fib);
        printf("Fibonacci(1..10)   : ");
        for (i = 1; i <= 10; i++)
                show( call(f, num(i)), i == 1 );
        printf("\n");

        return 0;
}
