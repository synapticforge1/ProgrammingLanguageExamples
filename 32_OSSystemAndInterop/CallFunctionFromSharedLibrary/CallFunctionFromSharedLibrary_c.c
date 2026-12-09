#include <stdio.h>
#include <dlfcn.h>

int main() {
    void *handle;
    int (*add)(int, int);

    handle = dlopen("add.so", RTLD_LAZY); // Load library
    if (!handle) {
        fprintf(stderr, "%s\n", dlerror());
        return 1;
    }

    // Write C function binding
    add = (int (*)(int, int)) dlsym(handle, "add"); // Lookup function in library
    if (!add) {
        fprintf(stderr, "%s\n", dlerror());
        dlclose(handle);
        return 1;
    }

    // Call the function and print the result
    printf("%d\n", add(1, 2));

    dlclose(handle); // Close the library
    return 0;
}