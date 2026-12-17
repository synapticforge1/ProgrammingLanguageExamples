// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC virtual clone() returning new T(*this) / new S(*this) is kept for T, S1 and S2 of the shared program.
#include <iostream>
#include <string>

class T
{
public:
  std::string myValue = "I'm a T.";
  virtual std::string name() { return "T"; }
  virtual void speak() { std::cout << name() << " Hello " << myValue << std::endl; }
  virtual T* clone() { return new T(*this); }
  virtual ~T() {}
};

class S1: public T
{
public:
  virtual std::string name() { return "S1"; }
  virtual void speak() { std::cout << name() << " Meow " << myValue << std::endl; }
  virtual S1* clone() { return new S1(*this); }
};

class S2: public T
{
public:
  virtual std::string name() { return "S2"; }
  virtual void speak() { std::cout << name() << " Woof " << myValue << std::endl; }
  virtual S2* clone() { return new S2(*this); }
};

int main()
{
  std::cout << "creating initial objects of types S1, S2, and T" << std::endl;
  T* a = new S1;
  a->myValue = "Green";
  a->speak();

  T* b = new S2;
  b->myValue = "Blue";
  b->speak();

  T* u = new T;
  u->myValue = "Purple";
  u->speak();

  std::cout << "Making copy of a as u, colors and types should match" << std::endl;
  delete u;
  u = a->clone();
  u->speak();
  a->speak();
  std::cout << "Assigning new color to u, A's color should be unchanged." << std::endl;
  u->myValue = "Orange";
  u->speak();
  a->speak();

  std::cout << "Assigning u to reference same object as b, colors and types should match" << std::endl;
  delete u;
  u = b;
  u->speak();
  b->speak();
  std::cout << "Assigning new color to u. Since u,b references same object b's color changes as well" << std::endl;
  u->myValue = "Yellow";
  u->speak();
  b->speak();

  delete a;
  delete b;
}
