// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

class MyClass
{
public:
  MyClass(): variable(0) {}
  void someMethod() { variable = 1; }
private:
  int variable;
};

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass
{
public:
  MyOtherClass(const std::string& name, const std::string& gender = "Male", const std::string& age = "-")
    : name(name), gender(gender), age(age) { ++count; }
  ~MyOtherClass() { --count; }
  static int count;  // Population of MyOtherClass objects
  std::string name, gender, age;
};
int MyOtherClass::count = 0;

int main()
{
  MyClass instance;          // an instance as a variable
  instance.someMethod();
  MyClass* pInstance = new MyClass;  // an instance on the free store
  pInstance->someMethod();
  delete pInstance;

  MyOtherClass person1("John");
  std::cout << "Name: " << person1.name << "\tGender: " << person1.gender << "\tAge: " << person1.age << "\n";
  std::cout << "\n";

  MyOtherClass person2("Jane", "Female", "23");
  std::cout << "Name: " << person2.name << "\tGender: " << person2.gender << "\tAge: " << person2.age << "\n";
  return 0;
}
