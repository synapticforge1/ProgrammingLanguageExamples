// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
  public static void main(String[] args) {
    MyClass obj = new MyClass();
    obj.someMethod();

    MyOtherClass person1 = new MyOtherClass("John", "Male", "-");
    System.out.println("Name: " + person1.name + "\tGender: " + person1.gender + "\tAge: " + person1.age);
    System.out.println();

    MyOtherClass person2 = new MyOtherClass("Jane", "Female", "23");
    System.out.println("Name: " + person2.name + "\tGender: " + person2.gender + "\tAge: " + person2.age);
  }
}

class MyClass {

  // instance variable
  private int variable;  // Note: instance variables are usually "private"

  /**
  * The constructor
  */
  public MyClass(){
    // creates a new instance
  }

  /**
  * A method
  */
  public void someMethod(){
   this.variable = 1;
  }
}

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass {
  static int count = 0;  // Population of MyOtherClass objects
  final String name, gender, age;

  MyOtherClass(String name, String gender, String age) {
    count++;
    this.name = name;
    this.gender = gender;
    this.age = age;
  }
}
