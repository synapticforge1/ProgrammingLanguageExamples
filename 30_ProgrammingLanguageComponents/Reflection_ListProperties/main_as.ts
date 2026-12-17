// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript compiles to WebAssembly and has no run-time reflection (D73): the class lists its own property names
// in a method and answers get(name), and the program walks that list, sorted by name.
class BaseExample {
  baseProp: string;
  protected protectedProp: string = "inherited protected value";
  constructor(baseProp: string) {
    this.baseProp = baseProp;
  }
}

class Example extends BaseExample {
  prop1: string;
  prop2: i32;
  private privateProp: string = "private value";

  constructor(prop1: string, prop2: i32, baseProp: string) {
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

  propertyNames(): string[] {
    return ["baseProp", "privateProp", "prop1", "prop2", "prop3", "prop4", "protectedProp"];
  }

  get(name: string): string {
    if (name == "baseProp") return this.baseProp;
    if (name == "privateProp") return this.privateProp;
    if (name == "prop1") return this.prop1;
    if (name == "prop2") return this.prop2.toString();
    if (name == "prop3") return this.prop3;
    if (name == "prop4") return this.prop4;
    return this.protectedProp;
  }
}

const example = new Example("abc", 1, "inherited public value");
const names = example.propertyNames();
for (let i = 0; i < names.length; i++) {
  const name = names[i];
  console.log(name.padEnd(13) + " -> " + example.get(name));
}
