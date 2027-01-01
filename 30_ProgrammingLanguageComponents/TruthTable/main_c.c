// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (TruthTable_c.c), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) and converted to the RC code's postfix form by to_postfix(), which is new; the table prints in the shared format (0 and 1, " : ").
// Changed (D99): an unmatched ")" and more than 24 variables are refused (both wrote outside their arrays).
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdlib.h>

#define TRUE 1
#define FALSE 0
#define STACK_SIZE 80
#define BUFFER_SIZE 100
#define MAX_VARS 24

typedef int bool;

typedef struct {
    char name;
    bool val;
} var;

typedef struct {
    int top;
    bool els[STACK_SIZE];
} stack_of_bool;

char expr[BUFFER_SIZE];
int expr_len;
var vars[MAX_VARS];
int vars_len;

/* stack manipulation functions */

bool is_full(stack_of_bool *sp) {
    return sp->top == STACK_SIZE - 1;
}

bool is_empty(stack_of_bool *sp) {
    return sp->top == -1;
}

bool peek(stack_of_bool *sp) {
    if (!is_empty(sp))
        return sp->els[sp->top];
    else {
        printf("Stack is empty.\n");
        exit(1);
    }
}

void push(stack_of_bool *sp, bool val) {
    if (!is_full(sp)) {
        sp->els[++(sp->top)] = val;
    }
    else {
        printf("Stack is full.\n");
        exit(1);
    }
}

bool pop(stack_of_bool *sp) {
    if (!is_empty(sp))
        return sp->els[(sp->top)--];
    else {
        printf("\nStack is empty.\n");
        exit(1);
    }
}

void make_empty(stack_of_bool *sp) {
    sp->top = -1;  
}

int elems_count(stack_of_bool *sp) {
    return (sp->top) + 1;  
}

bool is_operator(const char c) {
   return c == '&' || c == '|' || c == '!' || c == '^';
}

int vars_index(const char c) {
   int i;
   for (i = 0; i < vars_len; ++i) {
       if (vars[i].name == c) return i;
   }
   return -1;
}

bool eval_expr() {
    int i, vi;
    char e;
    stack_of_bool s;
    stack_of_bool *sp = &s;
    make_empty(sp);
    for (i = 0; i < expr_len; ++i) {
        e = expr[i];
        if (e == 'T')
            push(sp, TRUE);
        else if (e == 'F')
            push(sp, FALSE);
        else if((vi = vars_index(e)) >= 0) {
            push(sp, vars[vi].val);
        }
        else switch(e) {
            case '&':
                push(sp, pop(sp) & pop(sp));
                break;
            case '|':
                push(sp, pop(sp) | pop(sp));
                break;
            case '!':
                push(sp, !pop(sp));
                break;
            case '^':
                push(sp, pop(sp) ^ pop(sp));
                break;
            default:
                printf("\nNon-conformant character '%c' in expression.\n", e);
                exit(1);
        }
    }
    if (elems_count(sp) != 1) {
        printf("\nStack should contain exactly one element.\n");
        exit(1);
    }
    return peek(sp);
}

void set_vars(int pos) {
    int i;
    if (pos > vars_len) {
        printf("\nArgument to set_vars can't be greater than the number of variables.\n");
        exit(1);
    }
    else if (pos == vars_len) {
        for (i = 0; i < vars_len; ++i) {
            printf(i ? " %d" : "%d", vars[i].val ? 1 : 0);
        }
        printf(" : %d\n", eval_expr() ? 1 : 0);
    }
    else {
        vars[pos].val = FALSE;
        set_vars(pos + 1);
        vars[pos].val = TRUE;
        set_vars(pos + 1);
    }
}

int prec(char c) {
    return c == '&' ? 3 : c == '^' ? 2 : 1;
}

/* new: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix text the RC code evaluates */
void to_postfix(const char *src, char *out) {
    char ops[BUFFER_SIZE];
    int top = 0, n = 0;
    for (; *src; ++src) {
        char c = *src;
        if (isspace((unsigned char)c)) continue;
        if (c == '(') ops[top++] = c;
        else if (c == ')') {
            while (top > 0 && ops[top - 1] != '(') out[n++] = ops[--top];
            if (top == 0) {
                printf("\nUnmatched ')' in expression.\n");
                exit(1);
            }
            top--;
        }
        else if (is_operator(c)) {
            while (top > 0 && ops[top - 1] != '(' && prec(ops[top - 1]) >= prec(c)) out[n++] = ops[--top];
            ops[top++] = c;
        }
        else out[n++] = c;
    }
    while (top > 0) out[n++] = ops[--top];
    out[n] = '\0';
}

int main() {
    int i;
    char e;
    char line[BUFFER_SIZE];

    while (TRUE) {
        char *text = line;
        printf("\nBoolean expression: ");
        fflush(stdout);
        if (!fgets(line, BUFFER_SIZE, stdin)) break;
        i = strlen(line);
        while (i > 0 && isspace((unsigned char)line[i - 1])) line[--i] = '\0';
        while (isspace((unsigned char)*text)) text++;
        if (*text == '\0') break;
        to_postfix(text, expr);
        expr_len = strlen(expr);
        vars_len = 0;
        for (i = 0; i < expr_len; ++i) {
            e = expr[i];
            if (!is_operator(e) && e != 'T' && e != 'F' && vars_index(e) == -1) {
                if (vars_len == MAX_VARS) {
                    printf("\nToo many variables in expression.\n");
                    exit(1);
                }
                vars[vars_len].name = e;
                vars[vars_len].val = FALSE;
                vars_len++;
            }
        }
        printf("\n");
        for (i = 0; i < vars_len; ++i)
            printf(i ? " %c" : "%c", vars[i].name);
        printf(" : %s\n", text);
        set_vars(0);
    }
    printf("\nThank you\n");
    return 0;
}
