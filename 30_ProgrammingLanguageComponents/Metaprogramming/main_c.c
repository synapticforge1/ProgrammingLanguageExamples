// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to print the effect of each macro. See ATTRIBUTION.md.
// Changed (D72): the C preprocessor is the metaprogramming facility; the RC fragments (static assert, ITERATE_LIST,
// my_min) are joined into one program. sizeof(long)==8 became sizeof(long long)==8 (long is 4 bytes on Windows) and
// the my_min format string was fixed (%ll is not a conversion).
#include <stdio.h>

// http://stackoverflow.com/questions/3385515/static-assert-in-c
#define STATIC_ASSERT(COND,MSG) typedef char static_assertion_##MSG[(!!(COND))*2-1]
// token pasting madness:
#define COMPILE_TIME_ASSERT3(X,L) STATIC_ASSERT(X,static_assertion_at_line_##L)
#define COMPILE_TIME_ASSERT2(X,L) COMPILE_TIME_ASSERT3(X,L)
#define COMPILE_TIME_ASSERT(X)    COMPILE_TIME_ASSERT2(X,__LINE__)

COMPILE_TIME_ASSERT(sizeof(long long)==8);

//requires C99
typedef struct Node { const char *value; struct Node *next; } Node;
typedef struct { Node *head; } List;
#define ITERATE_LIST(n, list) \
 for(Node *n = (list)->head; n; n = n->next)

#define my_min(x, y) ((x) < (y) ? (x) : (y))
#define SHOW(e) printf("%s = %d\n", #e, (e))

int main()
{
    COMPILE_TIME_ASSERT(sizeof(int)==4);
    puts("static asserts passed at compile time");

    Node c = {"gamma", 0}, b = {"beta", &c}, a = {"alpha", &b};
    List list = {&a};
    ITERATE_LIST(n, &list)
    {
        printf("node value: %s\n", n->value);
    }

    printf("%.1f %d %lld\n", my_min(0.0f, 1.0f), my_min(1,2), my_min(1ll, 2ll));
    SHOW(my_min(7, 3) * 2);
    return 0;
}
