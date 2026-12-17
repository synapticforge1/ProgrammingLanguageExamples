// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no reflection (D73): the program keeps a table of property descriptors (name, kind, offset into the struct or a
// getter function) and walks it, which is what listing a real object's properties does. The table is in name order.
#include <stddef.h>
#include <stdio.h>

typedef struct {
    const char *base_prop;
    const char *protected_prop;
} BaseExample;

typedef struct {
    BaseExample base;
    const char *prop1;
    int prop2;
    const char *private_prop;
} Example;

static const char *prop3(const Example *e) { (void)e; return "property without backing field"; }
static const char *prop4(const Example *e) { (void)e; return "delegated value"; }

enum Kind { STR, INT, GETTER };

typedef struct {
    const char *name;
    enum Kind kind;
    size_t offset;                      // STR and INT: offset of the field in Example
    const char *(*getter)(const Example *); // GETTER: computed property
} Property;

static const Property properties[] = {
    {"base_prop", STR, offsetof(Example, base.base_prop), NULL},
    {"private_prop", STR, offsetof(Example, private_prop), NULL},
    {"prop1", STR, offsetof(Example, prop1), NULL},
    {"prop2", INT, offsetof(Example, prop2), NULL},
    {"prop3", GETTER, 0, prop3},
    {"prop4", GETTER, 0, prop4},
    {"protected_prop", STR, offsetof(Example, base.protected_prop), NULL},
};

int main(void) {
    Example example = {{"inherited public value", "inherited protected value"}, "abc", 1, "private value"};
    const char *base = (const char *)&example;
    for (size_t i = 0; i < sizeof properties / sizeof properties[0]; i++) {
        const Property *p = &properties[i];
        switch (p->kind) {
        case STR:    printf("%-13s -> %s\n", p->name, *(const char *const *)(base + p->offset)); break;
        case INT:    printf("%-13s -> %d\n", p->name, *(const int *)(base + p->offset)); break;
        case GETTER: printf("%-13s -> %s\n", p->name, p->getter(&example)); break;
        }
    }
    return 0;
}
