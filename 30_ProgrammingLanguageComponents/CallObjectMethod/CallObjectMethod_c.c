#include <stdio.h>

/* Define the MyClass structure */
typedef struct MyClass {
    /* No instance variables in the original Kotlin class */
} MyClass;

/* Declare the instance method prototype */
void MyClass_instanceMethod(MyClass *self, const char *s);

/* Declare the static method prototype */
void MyClass_staticMethod(const char *s);

/* Define the instance method */
void MyClass_instanceMethod(MyClass *self, const char *s) {
    printf("%s\n", s);
}

/* Define the static method */
void MyClass_staticMethod(const char *s) {
    printf("%s\n", s);
}

int main() {
    /* Create an instance of MyClass */
    MyClass mc;

    /* Call the instance method */
    MyClass_instanceMethod(&mc, "Hello instance world!");

    /* Call the static method */
    MyClass_staticMethod("Hello static world!");

    return 0;
}