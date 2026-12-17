// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript compiles to WebAssembly and keeps no run-time record of a class's methods (D73): MyClass keeps its own
// method table (name, visibility, function reference), built inside the class so it can name the protected and private
// methods, and the program lists it sorted by name.
class MySuperClass {
  mySuperClassMethod(): void {}
}

class Method {
  constructor(public name: string, public visibility: string, public fn: (c: MyClass) => void) {}
}

class MyClass extends MySuperClass {
  myPublicMethod(): void {}
  myInternalMethod(): void {}
  protected myProtectedMethod(): void {}
  private myPrivateMethod(): void {}

  static methods(): Array<Method> {
    const m = new Array<Method>();
    m.push(new Method("mySuperClassMethod", "public", (c: MyClass): void => c.mySuperClassMethod()));
    m.push(new Method("myPublicMethod", "public", (c: MyClass): void => c.myPublicMethod()));
    m.push(new Method("myInternalMethod", "public", (c: MyClass): void => c.myInternalMethod()));
    m.push(new Method("myProtectedMethod", "protected", (c: MyClass): void => c.myProtectedMethod()));
    m.push(new Method("myPrivateMethod", "private", (c: MyClass): void => c.myPrivateMethod()));
    return m;
  }
}

const methods = MyClass.methods();
methods.sort((a: Method, b: Method): i32 => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
console.log("List of methods declared in MyClass and its superclasses:\n");
for (let i = 0; i < methods.length; i++) {
  console.log(methods[i].name + ", " + methods[i].visibility);
}
