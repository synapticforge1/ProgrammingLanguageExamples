// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC virtual Name() and overriding Clone() are kept; T, S1 and S2 of the shared program replace T and S.
using System;

class T
{
    public string myValue = "I'm a T.";

    public virtual string Name()
    {
        return "T";
    }

    public virtual void Speak()
    {
        Console.WriteLine(Name() + " Hello " + myValue);
    }

    public virtual T Clone()
    {
        return new T { myValue = myValue };
    }
}

class S1 : T
{
    public override string Name()
    {
        return "S1";
    }

    public override void Speak()
    {
        Console.WriteLine(Name() + " Meow " + myValue);
    }

    public override T Clone()
    {
        return new S1 { myValue = myValue };
    }
}

class S2 : T
{
    public override string Name()
    {
        return "S2";
    }

    public override void Speak()
    {
        Console.WriteLine(Name() + " Woof " + myValue);
    }

    public override T Clone()
    {
        return new S2 { myValue = myValue };
    }
}

class Program
{
    static void Main()
    {
        Console.WriteLine("creating initial objects of types S1, S2, and T");
        T a = new S1();
        a.myValue = "Green";
        a.Speak();

        T b = new S2();
        b.myValue = "Blue";
        b.Speak();

        T u = new T();
        u.myValue = "Purple";
        u.Speak();

        Console.WriteLine("Making copy of a as u, colors and types should match");
        u = a.Clone();
        u.Speak();
        a.Speak();
        Console.WriteLine("Assigning new color to u, A's color should be unchanged.");
        u.myValue = "Orange";
        u.Speak();
        a.Speak();

        Console.WriteLine("Assigning u to reference same object as b, colors and types should match");
        u = b;
        u.Speak();
        b.Speak();
        Console.WriteLine("Assigning new color to u. Since u,b references same object b's color changes as well");
        u.myValue = "Yellow";
        u.Speak();
        b.Speak();
    }
}
