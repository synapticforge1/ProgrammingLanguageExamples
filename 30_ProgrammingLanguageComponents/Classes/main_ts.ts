// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
    static name2: number = 2;  // Class attribute

    private name1: number;  // Instance attribute

    constructor() {
        this.name1 = 0;
    }

    some_method(): void {
        this.name1 = 1;
        MyClass.name2 = 3;
    }
}

class MyOtherClass {
    static count: number = 0;  // Population of "MyOtherClass" objects

    name: string;
    gender: string;
    age: string;

    constructor(name: string, gender?: string, age?: number) {
        MyOtherClass.count += 1;
        this.name = name;
        this.gender = gender !== undefined ? gender : "Male";
        this.age = age !== undefined ? age.toString() : "-";
    }

    cleanup(): void {
        MyOtherClass.count -= 1;
    }
}

(function main() {
    const myclass = new MyClass();  // class name, invoked as a constructor

    const person1 = new MyOtherClass("John");
    console.log(`Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}`);
    console.log();

    const person2 = new MyOtherClass("Jane", "Female", 23);
    console.log(`Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}`);
}).call()
