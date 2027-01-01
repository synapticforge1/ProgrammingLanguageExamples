---
[dependencies]
serde = { version = "1.0.89", features = ["derive"] }
postcard = { version = "1.2", features = ["use-std"] }
---
// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data (an enum of Entity and Person, since Rust has no inheritance) and to work in work_rs/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
// Changed (D99): postcard replaces bincode, which is no longer maintained.
use std::fmt;
use std::fs;
use std::path::Path;

use postcard::{from_bytes, to_stdvec};
use serde::{Deserialize, Serialize};

#[derive(Debug, Serialize, Deserialize)]
enum Object {
    Entity { name: String },
    Person { name: String },
}

impl fmt::Display for Object {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            Object::Entity { name } => write!(f, "{}", name),
            Object::Person { name } => write!(f, "{}", name),
        }
    }
}

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work: &Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    panic!("cannot remove work_rs");
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let objects = vec![
        Object::Person {
            name: "Cletus".into(),
        },
        Object::Entity {
            name: "Entity".into(),
        },
    ];

    for object in &objects {
        println!("{}", object);
    }

    let work = Path::new("work_rs");
    remove_work(work);
    fs::create_dir_all(work)?;

    let serialized = to_stdvec(&objects)?;
    fs::write("work_rs/objects.dat", &serialized)?;
    println!("Serialized...");

    let bytes = fs::read("work_rs/objects.dat")?;
    let deserialized: Vec<Object> = from_bytes(&bytes)?;
    println!("Unserialized...");

    for object in &deserialized {
        println!("{}", object);
    }

    remove_work(work);
    Ok(())
}
