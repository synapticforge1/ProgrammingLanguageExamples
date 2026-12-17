// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// JavaScript has no private or protected methods: the visibility shown is the underscore naming convention.
class MySuperClass {
    mySuperClassMethod(): void {}
}

class MyClass extends MySuperClass {
    myPublicMethod(): void {}
    myInternalMethod(): void {}
    myProtectedMethod(): void {}
    myPrivateMethod(): void {}

    static listMethodsReport() {
        console.log(`List of methods declared in ${this.name} and its superclasses:\n`);
        
        const methodMap = new Map<string, string>();
        let obj = this.prototype;

        // Walk up the inheritance chain
        while (obj && obj !== Object.prototype) {
            Object.getOwnPropertyNames(obj).forEach(name => {
                if (name !== 'constructor' && typeof (obj as any)[name] === 'function') {
                    // Python logic: default to public, check underscores
                    let visibility = "public";
                    if (name.startsWith("_")) {
                        if (name.startsWith("__")) {
                            visibility = "private";
                        } else {
                            visibility = "protected";
                        }
                    }
                    methodMap.set(name, visibility);
                }
            });
            obj = Object.getPrototypeOf(obj);
        }

        // Sort alphabetically to match Python's common output order
        const sortedNames = Array.from(methodMap.keys()).sort();
        sortedNames.forEach(name => {
            console.log(`${name}, ${methodMap.get(name)}`);
        });
    }
}

MyClass.listMethodsReport();
