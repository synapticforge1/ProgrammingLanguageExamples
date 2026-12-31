// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct sMyClass
{
  int variable;
} *MyClass;

MyClass  MyClass_new()
{
  MyClass pthis = malloc(sizeof *pthis);
  pthis->variable = 0;
  return pthis;
}

void MyClass_delete(MyClass* pthis)
{
  if (pthis)
  {
    free(*pthis);
    *pthis = NULL;
  }
}

void MyClass_someMethod(MyClass pthis)
{
  pthis->variable = 1;
}

// The shared second class: a population counter, a name, a gender and an age.
typedef struct sMyOtherClass
{
  char *name;
  char *gender;
  char *age;
} *MyOtherClass;

static int MyOtherClass_count = 0;  // Population of MyOtherClass objects

MyOtherClass MyOtherClass_new(const char *name, const char *gender, const char *age)
{
  MyOtherClass pthis = malloc(sizeof *pthis);
  MyOtherClass_count++;
  pthis->name = strdup(name);
  pthis->gender = strdup(gender ? gender : "Male");
  pthis->age = strdup(age ? age : "-");
  return pthis;
}

void MyOtherClass_delete(MyOtherClass* pthis)
{
  if (pthis)
  {
    MyOtherClass_count--;
    free((*pthis)->name);
    free((*pthis)->gender);
    free((*pthis)->age);
    free(*pthis);
    *pthis = NULL;
  }
}

int main(void)
{
  MyClass obj = MyClass_new();
  MyClass_someMethod(obj);
  MyClass_delete(&obj);

  MyOtherClass person1 = MyOtherClass_new("John", NULL, NULL);
  printf("Name: %s\tGender: %s\tAge: %s\n", person1->name, person1->gender, person1->age);
  printf("\n");

  MyOtherClass person2 = MyOtherClass_new("Jane", "Female", "23");
  printf("Name: %s\tGender: %s\tAge: %s\n", person2->name, person2->gender, person2->age);

  MyOtherClass_delete(&person1);
  MyOtherClass_delete(&person2);
  return 0;
}
