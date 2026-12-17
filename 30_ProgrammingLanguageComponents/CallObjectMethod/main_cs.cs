// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code C sharp solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

class MyClass
{
    public void InstanceMethod(string s) { Console.WriteLine(s); }
    public static void StaticMethod(string s) { Console.WriteLine(s); }
}

class Program
{
    static void Main()
    {
        var myInstance = new MyClass();
        // Instance
        myInstance.InstanceMethod("Hello instance world!");
        // Static
        MyClass.StaticMethod("Hello static world!");
    }
}
