// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define LEAF (-2) /* an end of LEAF means "the current leafEnd" */

static int maxChar = 128;
static const char *text;
static int size;

/* node arrays; node 0 is the root, so a child slot of 0 means "no child" */
static int *startA, *endA, *linkA, *sidxA, *child;
static int nodeCount;

static int root, lastNewNode, activeNode, activeEdge, activeLength, remainingSuffixCount, leafEnd;

static int newNode(int start, int end) {
    int n = nodeCount++;
    startA[n] = start;
    endA[n] = end;
    linkA[n] = root;
    sidxA[n] = -1;
    return n;
}

static int edgeLength(int n) {
    if (n == root) {
        return 0;
    }
    return (endA[n] == LEAF ? leafEnd : endA[n]) - startA[n] + 1;
}

static int walkDown(int curr) {
    int len = edgeLength(curr);
    if (activeLength >= len) {
        activeEdge += len;
        activeLength -= len;
        activeNode = curr;
        return 1;
    }
    return 0;
}

static void extendSuffixTree(int pos) {
    unsigned char c = (unsigned char)text[pos];
    leafEnd = pos;
    remainingSuffixCount++;
    lastNewNode = -1;
    while (remainingSuffixCount > 0) {
        if (activeLength == 0) {
            activeEdge = pos;
        }
        int *slot = &child[activeNode * maxChar + (unsigned char)text[activeEdge]];
        if (*slot == 0) {
            *slot = newNode(pos, LEAF);
            if (lastNewNode != -1) {
                linkA[lastNewNode] = activeNode;
                lastNewNode = -1;
            }
        } else {
            int next = *slot;
            if (walkDown(next)) {
                continue;
            }
            if ((unsigned char)text[startA[next] + activeLength] == c) {
                if (lastNewNode != -1 && activeNode != root) {
                    linkA[lastNewNode] = activeNode;
                    lastNewNode = -1;
                }
                activeLength++;
                break;
            }
            int split = newNode(startA[next], startA[next] + activeLength - 1);
            child[activeNode * maxChar + (unsigned char)text[activeEdge]] = split;
            child[split * maxChar + c] = newNode(pos, LEAF);
            startA[next] += activeLength;
            child[split * maxChar + (unsigned char)text[startA[next]]] = next;
            if (lastNewNode != -1) {
                linkA[lastNewNode] = split;
            }
            lastNewNode = split;
        }
        remainingSuffixCount--;
        if (activeNode == root && activeLength > 0) {
            activeLength--;
            activeEdge = pos - remainingSuffixCount + 1;
        } else if (activeNode != root) {
            activeNode = linkA[activeNode];
        }
    }
}

static void setSuffixIndexByDFS(int n, int labelHeight) {
    int leaf = 1;
    for (int i = 0; i < maxChar; i++) {
        int c = child[n * maxChar + i];
        if (c != 0) {
            leaf = 0;
            setSuffixIndexByDFS(c, labelHeight + edgeLength(c));
        }
    }
    if (leaf) {
        sidxA[n] = size - labelHeight;
    }
}

static void buildSuffixTree(const char *s, int alphabet) {
    text = s;
    maxChar = alphabet;
    size = (int)strlen(s);
    int maxNodes = 2 * size + 2;
    startA = malloc(maxNodes * sizeof(int));
    endA = malloc(maxNodes * sizeof(int));
    linkA = malloc(maxNodes * sizeof(int));
    sidxA = malloc(maxNodes * sizeof(int));
    child = calloc((size_t)maxNodes * maxChar, sizeof(int));
    nodeCount = 0;
    root = 0;
    root = newNode(-1, -1);
    activeNode = root;
    activeEdge = -1;
    activeLength = 0;
    remainingSuffixCount = 0;
    leafEnd = -1;
    for (int i = 0; i < size; i++) {
        extendSuffixTree(i);
    }
    setSuffixIndexByDFS(root, 0);
}

static void freeSuffixTree(void) {
    free(startA);
    free(endA);
    free(linkA);
    free(sidxA);
    free(child);
}

static void doTraversal(int n, int labelHeight, int *maxHeight, int *substringStartIndex) {
    if (sidxA[n] == -1) {
        for (int i = 0; i < maxChar; i++) {
            int c = child[n * maxChar + i];
            if (c != 0) {
                doTraversal(c, labelHeight + edgeLength(c), maxHeight, substringStartIndex);
            }
        }
    } else if (sidxA[n] > -1 && *maxHeight < labelHeight - edgeLength(n)) {
        *maxHeight = labelHeight - edgeLength(n);
        *substringStartIndex = sidxA[n];
    }
}

static void getLongestRepeatedSubstring(const char *label) {
    int maxHeight = 0;
    int substringStartIndex = 0;
    doTraversal(root, 0, &maxHeight, &substringStartIndex);
    printf("  %s is: ", label[0] == '\0' ? text : label);
    if (maxHeight == 0) {
        printf("No repeated substring");
    } else {
        printf("%.*s", maxHeight, text + substringStartIndex);
    }
    printf("\n");
}

int main(void) {
    const char *tests[] = {
        "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
        "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$",
    };
    printf("Longest Repeated Substring in:\n\n");
    for (int i = 0; i < 8; i++) {
        buildSuffixTree(tests[i], 128);
        getLongestRepeatedSubstring("");
        freeSuffixTree();
    }
    printf("\n");

    FILE *f = fopen("rsc/piDigits.txt", "rb");
    if (f == NULL) {
        fprintf(stderr, "cannot open rsc/piDigits.txt\n");
        return 1;
    }
    char *piStr = malloc(100100);
    size_t got = fread(piStr, 1, 100099, f);
    piStr[got] = '\0';
    fclose(f);

    int numbers[] = {1000, 10000, 100000};
    for (int k = 0; k < 3; k++) {
        int number = numbers[k];
        clock_t start = clock();
        char *s = malloc(number + 2);
        memcpy(s, piStr, number);
        s[number] = '$';
        s[number + 1] = '\0';
        char label[64];
        snprintf(label, sizeof label, "first %d d.p. of Pi", number);
        buildSuffixTree(s, 58);
        getLongestRepeatedSubstring(label);
        freeSuffixTree();
        free(s);
        fprintf(stderr, "  (this took %.0fms)\n", (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC);
    }
    free(piStr);
    printf("\nTimings are written to stderr.\n");
    return 0;
}
