// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for this toolchain (zig run has no libxml2, so a small hand-written DOM replaces xmlNewDoc/xmlNewNode/xmlAddChild/xmlSaveFile and the result goes to stdout). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

// A minimal DOM: an element has a name, text and child elements.
typedef struct Node {
    const char *name;
    const char *text;
    struct Node *children[8];
    int count;
} Node;

static Node *newNode(const char *name, const char *text) {
    Node *n = calloc(1, sizeof(Node));
    n->name = name;
    n->text = text;
    return n;
}

static void addChild(Node *parent, Node *child) { parent->children[parent->count++] = child; }

// Pretty-print like Python's minidom: text-only elements stay on one line.
static void serialize(const Node *n, int depth) {
    printf("%*s", 4 * depth, "");
    if (n->count == 0) {
        printf("<%s>%s</%s>\n", n->name, n->text, n->name);
        return;
    }
    printf("<%s>\n", n->name);
    for (int i = 0; i < n->count; i++) serialize(n->children[i], depth + 1);
    printf("%*s</%s>\n", 4 * depth, "", n->name);
}

static void freeNode(Node *n) {
    for (int i = 0; i < n->count; i++) freeNode(n->children[i]);
    free(n);
}

int main(void) {
    Node *root = newNode("root", "");
    Node *node = newNode("element", "Some text here");
    addChild(root, node);

    printf("<?xml version=\"1.0\" ?>\n");
    serialize(root, 0);

    freeNode(root);
    return 0;
}
