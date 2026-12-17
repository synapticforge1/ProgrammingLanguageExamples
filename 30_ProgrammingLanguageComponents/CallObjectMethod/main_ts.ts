// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
        instanceMethod(s: string): void {
            console.log(s);
        }

        static staticMethod(s: string): void {
            console.log(s);
        }
    }

    function main() {
        const mc = new MyClass();
        mc.instanceMethod("Hello instance world!");
        MyClass.staticMethod("Hello static world!");
    }

    main();
