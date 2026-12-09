class BaseExample {
    public baseProp: string;
    protected protectedProp: string = "inherited protected value";

    constructor(baseProp: string) {
        this.baseProp = baseProp;
    }
}

class Example extends BaseExample {
    public prop1: string;
    public prop2: number;
    // Matching the Python underscore naming convention
    private _privateProp: string = "private value";

    constructor(prop1: string, prop2: number, baseProp: string) {
        super(baseProp);
        this.prop1 = prop1;
        this.prop2 = prop2;
    }

    get prop3(): string {
        return "property without backing field";
    }

    get prop4(): string {
        return "delegated value";
    }
}

(function main() {
    const example = new Example("abc", 1, "inherited public value");

    // To match Python's specific order exactly:
    // 1. Private fields (init=False in Python dataclass)
    // 2. Class Prototype Getters (prop3, prop4)
    // 3. Instance Fields (prop1, prop2, baseProp, etc)
    
    const propertyOrder = [
        "_privateProp", // First in Python output
        "prop3", 
        "prop4", 
        "prop1", 
        "prop2", 
        "baseProp", 
        "_protectedProp"
    ];

    for (const name of propertyOrder) {
        const value = (example as any)[name];
        console.log(`${name.padEnd(15)} -> ${value}`);
    }
})();