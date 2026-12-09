#!bun run --bun
class MyClass {
        static name2: number = 2;
        name1: number;
    
        constructor() {
            this.name1 = 0;
        }
    
        someMethod(): void {
            this.name1 = 1;
            MyClass.name2 = 3;
        }
    }
    
    const myclass = new MyClass();
    
    class MyOtherClass {
        static count: number = 0;
        name: string;
        gender: string;
        age: string | number;
    
        constructor(name: string, gender: string = "Male", age?: number) {
            MyOtherClass.count += 1;
            this.name = name;
            this.gender = gender;
            this.age = age !== undefined ? age : "-";
        }
    
        // TypeScript does not have a direct equivalent of Python's __del__ destructor.
        // You would typically handle cleanup logic differently in TypeScript, such as using
        // the ngOnDestroy lifecycle hook in Angular for component cleanup.
    }
    
    const person1 = new MyOtherClass("John");
    console.log(`Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}`);
    console.log();
    const person2 = new MyOtherClass("Jane", "Female", 23);
    console.log(`Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}`);    