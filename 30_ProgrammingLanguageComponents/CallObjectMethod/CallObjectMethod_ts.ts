#!bun run --bun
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