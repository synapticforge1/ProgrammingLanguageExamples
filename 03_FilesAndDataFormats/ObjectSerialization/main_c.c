// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no classes or serialization library: Person embeds Entity first and print is a function pointer; the objects are written by hand (tag byte, 32-bit length, name) to work_c/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
#define _DEFAULT_SOURCE /* usleep on Linux with -std=c17 */
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#ifdef _WIN32
#include <direct.h>
#include <io.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define EXISTS(p) (_access(p, 0) == 0)
#define SLEEP_MS(n) Sleep(n)
#else
#include <sys/stat.h>
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#define EXISTS(p) (access(p, F_OK) == 0)
#define SLEEP_MS(n) usleep((n) * 1000)
#endif

typedef struct Entity {
    int tag;                              // 0 = Entity, 1 = Person
    char name[32];
    void (*print)(const struct Entity *);
} Entity;

typedef struct {
    Entity base;                          // Person inherits from Entity
} Person;

static void print_name(const Entity *e) { printf("%s\n", e->name); }

static void entity_init(Entity *e) {
    e->tag = 0;
    strcpy(e->name, "Entity");
    e->print = print_name;
}

static void person_init(Person *p) {      // override the constructor
    entity_init(&p->base);
    p->base.tag = 1;
    strcpy(p->base.name, "Cletus");
}

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        remove("work_c/objects.dat");
        RMDIR("work_c");
        if (!EXISTS("work_c")) return;
        SLEEP_MS(20);
    }
}

static void put_object(FILE *f, const Entity *e) {
    uint32_t n = (uint32_t)strlen(e->name);
    unsigned char head[5] = {(unsigned char)e->tag, (unsigned char)n, (unsigned char)(n >> 8),
                             (unsigned char)(n >> 16), (unsigned char)(n >> 24)};
    fwrite(head, 1, 5, f);
    fwrite(e->name, 1, n, f);
}

// read one object back: the tag decides the class
static int get_object(FILE *f, Entity *out) {
    unsigned char head[5];
    if (fread(head, 1, 5, f) != 5) return 0;
    uint32_t n = head[1] | (head[2] << 8) | (head[3] << 16) | ((uint32_t)head[4] << 24);
    if (head[0] == 1) person_init((Person *)out); else entity_init(out);
    if (n >= sizeof out->name) return 0;
    if (fread(out->name, 1, n, f) != n) return 0;
    out->name[n] = 0;
    return 1;
}

int main(void) {
    Person instance1;
    person_init(&instance1);
    instance1.base.print(&instance1.base);

    Entity instance2;
    entity_init(&instance2);
    instance2.print(&instance2);

    remove_work();
    if (MKDIR("work_c") == -1 && errno != EEXIST) {
        perror("Unable to create work folder");
        return 1;
    }

    // Serialize
    FILE *target = fopen("work_c/objects.dat", "wb");
    if (!target) { perror("objects.dat"); return 1; }
    put_object(target, &instance1.base);
    put_object(target, &instance2);
    fclose(target);
    printf("Serialized...\n");

    // Unserialize
    Person i1;
    Entity i2;
    target = fopen("work_c/objects.dat", "rb");
    if (!target) { perror("objects.dat"); return 1; }
    int ok = get_object(target, &i1.base) && get_object(target, &i2);
    fclose(target);
    if (!ok) { fprintf(stderr, "unreadable objects.dat\n"); return 1; }
    printf("Unserialized...\n");

    i1.base.print(&i1.base);
    i2.print(&i2);
    remove_work();
    return 0;
}
