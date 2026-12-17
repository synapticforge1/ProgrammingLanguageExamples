---
[dependencies]
indexmap = "2.13.0"
---

// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no run-time reflection (D73): the program builds the property map by hand (an IndexMap in Python's order).
use indexmap::IndexMap;

struct BaseExample {
    pub base_prop: String,
    pub(crate) protected_prop: String,
}

struct Example {
    base: BaseExample,
    pub prop1: String,
    pub prop2: i32,
    private_prop: String,
    // Note: prop4 is computed in Python, so we'll treat it as a method here
}

impl Example {
    fn new(prop1: &str, prop2: i32, base_prop: &str) -> Self {
        Self {
            base: BaseExample {
                base_prop: base_prop.to_string(),
                protected_prop: "inherited protected value".to_string(),
            },
            prop1: prop1.to_string(),
            prop2,
            private_prop: "private value".to_string(),
        }
    }

    fn prop3(&self) -> &str {
        "property without backing field"
    }

    fn prop4(&self) -> &str {
        "delegated value"
    }

    /// This creates the equivalent of the `props` dictionary in your Python script
    fn get_props(&self) -> IndexMap<&str, String> {
        let mut props = IndexMap::new();

        // 1. First in Python output: _private_prop
        props.insert("_private_prop", self.private_prop.clone());

        // 2. Next: The @properties (prop3, prop4)
        props.insert("prop3", self.prop3().to_string());
        props.insert("prop4", self.prop4().to_string());

        // 3. Next: The initialized fields (prop1, prop2)
        props.insert("prop1", self.prop1.clone());
        props.insert("prop2", self.prop2.to_string());

        // 4. Finally: The base/inherited properties
        props.insert("base_prop", self.base.base_prop.clone());
        props.insert("_protected_prop", self.base.protected_prop.clone());

        props
    }
}

fn main() {
    let example = Example::new("abc", 1, "inherited public value");
    let props = example.get_props();

    // Matching the Python for-loop and formatting
    for (name, value) in props {
        println!("{:<13} -> {}", name, value);
    }
}