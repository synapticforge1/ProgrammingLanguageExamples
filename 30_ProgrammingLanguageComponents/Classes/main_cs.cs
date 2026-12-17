// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

public class MyClass
{
    public MyClass()
    {
    }
    public void SomeMethod()
    {
        _variable = 1;
    }
    private int _variable;
    public int Variable
    {
        get { return _variable; }
        set { _variable = value; }
    }
}

// The shared second class: a population counter, a name, a gender and an age.
public class MyOtherClass
{
    public static int Count = 0;  // Population of MyOtherClass objects
    public string Name, Gender, Age;
    public MyOtherClass(string name, string gender = "Male", string age = "-")
    {
        Count++;
        Name = name;
        Gender = gender;
        Age = age;
    }
}

public class Program
{
    public static void Main()
    {
        // instantiate it
        MyClass instance = new MyClass();
        // invoke the method
        instance.SomeMethod();
        // set the variable
        instance.Variable = 99;

        MyOtherClass person1 = new MyOtherClass("John");
        Console.WriteLine("Name: " + person1.Name + "\tGender: " + person1.Gender + "\tAge: " + person1.Age);
        Console.WriteLine();

        MyOtherClass person2 = new MyOtherClass("Jane", "Female", "23");
        Console.WriteLine("Name: " + person2.Name + "\tGender: " + person2.Gender + "\tAge: " + person2.Age);
    }
}
