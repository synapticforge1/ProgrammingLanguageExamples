#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>

#define MAX_CHAR 128

struct Node {
    struct Node** children;
    struct Node* suffixLink;
    int start;
    int* end;
    int suffixIndex;
};

char* text;
struct Node* root;
struct Node* lastNewNode;
struct Node* activeNode;
int activeEdge;
int activeLength;
int remainingSuffixCount;
int leafEnd;
int* rootEnd;
int* splitEnd;
int size;

struct Node* newNode(int start, int* end) {
    struct Node* node = (struct Node*)malloc(sizeof(struct Node));
    node->children = (struct Node**)malloc(MAX_CHAR * sizeof(struct Node*));
    node->suffixLink = root;
    node->start = start;
    node->end = end;
    node->suffixIndex = -1;
    return node;
}

int edgeLength(struct Node* n) {
    if (n == root) {
        return 0;
    }
    return *(n->end) - n->start + 1;
}

int walkDown(struct Node* currNode) {
    if (activeLength >= edgeLength(currNode)) {
        activeEdge += edgeLength(currNode);
        activeLength -= edgeLength(currNode);
        activeNode = currNode;
        return 1;
    }
    return 0;
}

void extendSuffixTree(int pos) {
    leafEnd = pos;
    remainingSuffixCount++;
    lastNewNode = NULL;
    while (remainingSuffixCount > 0) {
        if (activeLength == 0) {
            activeEdge = pos;
        }
        if (activeNode->children[text[activeEdge]] == NULL) {
            activeNode->children[text[activeEdge]] = newNode(pos, &leafEnd);
            if (lastNewNode != NULL) {
                lastNewNode->suffixLink = activeNode;
                lastNewNode = NULL;
            }
        } else {
            struct Node* next = activeNode->children[text[activeEdge]];
            if (walkDown(next)) {
                continue;
            }
            if (text[next->start + activeLength] == text[pos]) {
                if (lastNewNode != NULL && activeNode != root) {
                    lastNewNode->suffixLink = activeNode;
                    lastNewNode = NULL;
                }
                activeLength++;
                break;
            }
            int temp = next->start + activeLength - 1;
            splitEnd = &temp;
            struct Node* split = newNode(next->start, splitEnd);
            activeNode->children[text[activeEdge]] = split;
            split->children[text[pos]] = newNode(pos, &leafEnd);
            next->start += activeLength;
            split->children[text[next->start]] = next;
            if (lastNewNode != NULL) {
                lastNewNode->suffixLink = split;
            }
            lastNewNode = split;
        }
        remainingSuffixCount--;
        if (activeNode == root && activeLength > 0) {
            activeLength--;
            activeEdge = pos - remainingSuffixCount + 1;
        } else if (activeNode != root) {
            activeNode = activeNode->suffixLink;
        }
    }
}

void setSuffixIndexByDFS(struct Node* n, int labelHeight) {
    if (n == NULL) {
        return;
    }
    if (n->start != -1) {
        // Do something with suffix index
    }
    int leaf = 1;
    for (int i = 0; i < MAX_CHAR; i++) {
        if (n->children[i] != NULL) {
            leaf = 0;
            setSuffixIndexByDFS(n->children[i], labelHeight + edgeLength(n->children[i]));
        }
    }
    if (leaf == 1) {
        n->suffixIndex = size - labelHeight;
        // Do something with suffix index
    }
}

void buildSuffixTree() {
    size = strlen(text);
    int temp = -1;
    rootEnd = &temp;
    root = newNode(-1, rootEnd);
    activeNode = root;
    for (int i = 0; i < size; i++) {
        extendSuffixTree(i);
    }
    int labelHeight = 0;
    setSuffixIndexByDFS(root, labelHeight);
}

void doTraversal(struct Node* n, int labelHeight, int* maxHeight, int* substringStartIndex) {
    if (n == NULL) {
        return;
    }
    if (n->suffixIndex == -1) {
        for (int i = 0; i < MAX_CHAR; i++) {
            if (n->children[i] != NULL) {
                doTraversal(n->children[i], labelHeight + edgeLength(n->children[i]), maxHeight, substringStartIndex);
            }
        }
    } else if (n->suffixIndex > -1 && (*maxHeight < labelHeight - edgeLength(n))) {
        *maxHeight = labelHeight - edgeLength(n);
        *substringStartIndex = n->suffixIndex;
    }
}

void getLongestRepeatedSubstring(char* s) {
    int maxHeight = 0;
    int substringStartIndex = 0;
    doTraversal(root, 0, &maxHeight, &substringStartIndex);
    if (strcmp(s, "") == 0) {
        printf("  %s is: ", text);
    } else {
        printf("  %s is: ", s);
    }
    int k = 0;
    for (; k < maxHeight; k++) {
        printf("%c", text[k + substringStartIndex]);
    }
    if (k == 0) {
        printf("No repeated substring");
    }
    printf("\n");
}

double calculatePi() {
    double one = 1;
    double two = 2;
    double four = 4;
    int prec = 325 * 1024;
    double a = 1;
    double g = 0;
    double t = 0;
    double u = 0;
    g = a / sqrt(two);
    double sum = 0;
    double pow = 2;
    while (a != g) {
        t = (a + g) / two;
        g = sqrt(a * g);
        a = t;
        pow *= two;
        t = (a * a) - (g * g);
        sum += t * pow;
    }
    t = (a * a) * four;
    double pi = t / (one - sum);
    return pi;
}

int main() {
    char* tests[] = {
        "GEEKSFORGEEKS$",
        "AAAAAAAAAA$",
        "ABCDEFG$",
        "ABABABA$",
        "ATCGATCGA$",
        "banana$",
        "abcpqrabpqpq$",
        "pqrpqpqabab$"
    };
    printf("Longest Repeated Substring in:\n");
    for (int i = 0; i < sizeof(tests) / sizeof(tests[0]); i++) {
        text = tests[i];
        buildSuffixTree();
        getLongestRepeatedSubstring("");
    }
    printf("\n");
    double pi = calculatePi();
    char piStr[326];
    sprintf(piStr, "%.325f", pi);
    piStr[0] = '3';
    piStr[1] = '.';
    int numbers[] = {1000, 10000, 100000};
    for (int i = 0; i < sizeof(numbers) / sizeof(numbers[0]); i++) {
        clock_t start = clock();
        int number = numbers[i];
        text = (char*)malloc((number + 1) * sizeof(char));
        strncpy(text, piStr, number);
        text[number] = '$';
        buildSuffixTree();
        char s[50];
        sprintf(s, "first %d d.p. of Pi", number);
        getLongestRepeatedSubstring(s);
        clock_t end = clock();
        double elapsed = (double)(end - start) / CLOCKS_PER_SEC;
        printf("  (this took %f seconds)\n\n", elapsed);
        free(text);
    }
    return 0;
}


