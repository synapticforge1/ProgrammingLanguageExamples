// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no classes; a struct with `fn Type.method` functions plays one, and `Type::methods` lists a type's methods at
// compile time (it shows no access levels: C3 ignores @private and @local on methods). MyClass embeds MySuperClass with
// `inline`, so its method list includes the inherited method; the program sorts it by name.
import std::io;
import std::collections::list;

struct MySuperClass { int unused; }
fn void MySuperClass.mySuperClassMethod(&self) {}

struct MyClass
{
    inline MySuperClass base;
}
fn void MyClass.myPublicMethod(&self) {}
fn void MyClass.myInternalMethod(&self) {}
fn void MyClass.myProtectedMethod(&self) {}
fn void MyClass.myPrivateMethod(&self) {}

fn int main()
{
    List{String} names;
    names.tinit();
    $foreach $m : MyClass::methods:
        names.push($m);
    $endforeach
    // insertion sort by name
    for (int i = 1; i < (int)names.len(); i++)
    {
        String key = names[(sz)i];
        int j = i - 1;
        while (j >= 0 && names[(sz)j].compare_to(key) > 0)
        {
            names[(sz)j + 1] = names[(sz)j];
            j--;
        }
        names[(sz)j + 1] = key;
    }
    io::printn("List of methods declared in MyClass and its superclasses:\n");
    foreach (n : names) io::printn(n);
    return 0;
}
