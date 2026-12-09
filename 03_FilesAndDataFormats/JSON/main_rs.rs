---
[dependencies]
serde_json = "1.0"
indexmap = { version = "2.0", features = ["serde"] }
---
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

    println!("{}", json_string); // Now matches TS order: {"blue":[1,2],"ocean":"water"}
    println!("{:?}", sample);
    println!("{:?}", data);
}