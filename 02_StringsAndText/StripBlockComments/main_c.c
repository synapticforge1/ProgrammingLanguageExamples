// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's C solution strips only non-nested comments from a file, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Strips first nest of block comments; returns a new malloc'd string */
static char *commentstripper1(const char *txt, const char *deliml, const char *delimr) {
    const char *a = strstr(txt, deliml);
    if (a == NULL) {
        return strdup(txt);
    }
    size_t head = (size_t)(a - txt);
    char *rest = commentstripper1(a + strlen(deliml), deliml, delimr);
    char *b = strstr(rest, delimr);
    if (b == NULL) {
        fprintf(stderr, "Cannot find closing comment delimiter in %s\n", rest);
        exit(1);
    }
    b += strlen(delimr);
    char *out = malloc(head + strlen(b) + 1);
    memcpy(out, txt, head);
    strcpy(out + head, b);
    free(rest);
    return out;
}

/* Strips nests of block comments; the caller gives the delimiters */
static char *commentstripper(const char *txt, const char *deliml, const char *delimr) {
    char *cur = strdup(txt);
    while (strstr(cur, deliml) != NULL) {
        char *next = commentstripper1(cur, deliml, delimr);
        free(cur);
        cur = next;
    }
    return cur;
}

int main(void) {
    const char *sample1 =
        "  /**\n"
        "   * Some comments\n"
        "   * longer comments here that we can parse.\n"
        "   *\n"
        "   * Rahoo \n"
        "   */\n"
        "   function subroutine() {\n"
        "    a = /* inline comment */ b + c ;\n"
        "   }\n"
        "   /*/ <-- tricky comments */\n"
        "\n"
        "   /**\n"
        "    * Another comment.\n"
        "    */\n"
        "    function something() {\n"
        "    }";
    const char *sample2 =
        "  /**\n"
        "   * Some comments\n"
        "   * longer comments here that we can parse.\n"
        "   *\n"
        "   * Rahoo \n"
        "   *//*\n"
        "   function subroutine() {\n"
        "    a = /* inline comment */ b + c ;\n"
        "   }\n"
        "   /*/ <-- tricky comments */\n"
        "   */\n"
        "   /**\n"
        "    * Another comment.\n"
        "    */\n"
        "    function something() {\n"
        "    }";
    char *s;

    printf("\nNON-NESTED BLOCK COMMENT EXAMPLE:\n");
    s = commentstripper(sample1, "/*", "*/");
    puts(s);
    free(s);

    printf("\nNESTED BLOCK COMMENT EXAMPLE:\n");
    s = commentstripper(sample2, "/*", "*/");
    puts(s);
    free(s);
    return 0;
}
