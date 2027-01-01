---
[dependencies]
serde_json = "1.0.157"
indexmap = { version = "2.0", features = ["serde"] }
---
// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints the serialized sample in compact form and the loaded foo and bar, the same lines every language prints (the Debug lines differ per language).
// Changed (D99): serde_json 1.0.157 or later (older versions have a known security problem).
use serde_json::{json, Value};
use indexmap::IndexMap; // Import IndexMap

fn main() {
    let data_str = r#"{ "foo": 1, "bar": [10, "apples"] }"#;
    let data: Value = serde_json::from_str(data_str).unwrap();

    // Use IndexMap to preserve insertion order
    let mut sample: IndexMap<String, Value> = IndexMap::new();
    sample.insert("blue".to_string(), json!([1, 2]));
    sample.insert("ocean".to_string(), json!("water"));

    let json_string = serde_json::to_string(&sample).unwrap();

    println!("{}", json_string); // {"blue":[1,2],"ocean":"water"}
    println!("foo = {}", data["foo"]);
    println!("bar = {}", serde_json::to_string(&data["bar"]).unwrap());
}
