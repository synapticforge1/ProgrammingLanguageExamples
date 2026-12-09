#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct MyClass {
    int name1;
} MyClass;

int MyClass_name2 = 2;

void MyClass_init(MyClass *self) {
    self->name1 = 0;
}

void MyClass_someMethod(MyClass *self) {
    self->name1 = 1;
    MyClass_name2 = 3;
}

typedef struct MyOtherClass {
    char *name;
    char *gender;
    char *age;
} MyOtherClass;

int MyOtherClass_count = 0;

void MyOtherClass_init(MyOtherClass *self, const char *name, const char *gender, const char *age) {
    MyOtherClass_count++;
    self->name = strdup(name);
    self->gender = gender ? strdup(gender) : strdup("Male");
    self->age = age ? strdup(age) : strdup("-");
}

void MyOtherClass_del(MyOtherClass *self) {
    MyOtherClass_count--;
    free(self->name);
    free(self->gender);
    free(self->age);
}

int main() {
    MyClass myclass;
    MyClass_init(&myclass);

    MyOtherClass person1;
    MyOtherClass_init(&person1, "John", NULL, NULL);
    printf("Name: %s\tGender: %s\tAge: %s\n", person1.name, person1.gender, person1.age);
    printf("\n");

    MyOtherClass person2;
    MyOtherClass_init(&person2, "Jane", "Female", "23");
    printf("Name: %s\tGender: %s\tAge: %s\n", person2.name, person2.gender, person2.age);

    MyOtherClass_del(&person1);
    MyOtherClass_del(&person2);

    return 0;
}