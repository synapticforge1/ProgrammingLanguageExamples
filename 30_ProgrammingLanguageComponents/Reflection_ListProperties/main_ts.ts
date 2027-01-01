// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the hard-coded name list is replaced by run-time reflection (own fields, then the prototype's getters), sorted by name; the old list asked for `_protectedProp` and printed `undefined` for it.
// Changed (D102): the list is sorted by name (a leading underscore does not count), as in the other languages.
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

    // Own fields come from the instance, the getters from its prototype.
    const names = new Set<string>(Object.getOwnPropertyNames(example));
    for (let p = Object.getPrototypeOf(example); p !== Object.prototype; p = Object.getPrototypeOf(p)) {
        for (const name of Object.getOwnPropertyNames(p)) {
            if (name !== "constructor") names.add(name);
        }
    }

    const key = (name: string) => name.replace(/^_/, "");
    for (const name of [...names].sort((a, b) => key(a) < key(b) ? -1 : 1)) {
        const value = (example as any)[name];
        console.log(`${name.padEnd(13)} -> ${value}`);
    }
})();
