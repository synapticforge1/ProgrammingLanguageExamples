---
[dependencies]
---
// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the path is rsc/rosetta.conf (the leading slash made it absolute and nothing was found); the map keeps insertion order (a HashMap printed in a different order each run); SEEDSREMOVED is read like the Python; a list prints as ['a', 'b'] like the Python.
use std::env;
use std::fs::File;
use std::io::{self, BufRead, BufReader};
use std::path::PathBuf;

#[derive(Debug)]
struct Configuration {
    pub map: Vec<(String, ConfigValue)>,
}

#[derive(Debug)]
enum ConfigValue {
    Text(String),
    Boolean(bool),
    List(Vec<String>),
}

// Suppress the warnings since these are "helper" getters
#[allow(dead_code)]
impl Configuration {
    fn get(&self, key: &str) -> Option<&ConfigValue> {
        self.map.iter().find(|(k, _)| k == key).map(|(_, v)| v)
    }

    fn full_name(&self) -> &str {
        if let Some(ConfigValue::Text(s)) = self.get("Full Name") { s } else { "" }
    }

    fn favorite_fruit(&self) -> &str {
        if let Some(ConfigValue::Text(s)) = self.get("Favorite Fruit") { s } else { "" }
    }

    fn needs_peeling(&self) -> bool {
        if let Some(ConfigValue::Boolean(b)) = self.get("Needs Peeling") { *b } else { true }
    }

    fn other_family(&self) -> Vec<String> {
        if let Some(ConfigValue::List(l)) = self.get("Other Family") { l.clone() } else { vec![] }
    }
}

// Insert or replace, keeping the position of an existing key.
fn put(map: &mut Vec<(String, ConfigValue)>, key: &str, value: ConfigValue) {
    if let Some(entry) = map.iter_mut().find(|(k, _)| k == key) {
        entry.1 = value;
    } else {
        map.push((key.to_string(), value));
    }
}

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().collect();
    
    // Get the current directory
    let mut default_path = env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
    default_path.push("rsc/rosetta.conf");

    // Logic: Use arg[1] ONLY if it exists AND is not the word "run" (common in some IDE wrappers)
    // and if it actually points to an existing file.
    let config_path = if args.len() > 1 && args[1] != "run" {
        let provided_path = PathBuf::from(&args[1]);
        if provided_path.exists() {
            provided_path
        } else {
            default_path
        }
    } else {
        default_path
    };

    let file = match File::open(&config_path) {
        Ok(f) => f,
        Err(_) => {
            eprintln!("Error: Configuration file not found: {:?}", config_path);
            // Print current dir to help debugging
            if let Ok(current) = env::current_dir() {
                println!("Looked in: {:?}", current);
            }
            return Ok(());
        }
    };
    
    let reader = BufReader::new(file);
    let mut configuration_map: Vec<(String, ConfigValue)> = Vec::new();
    
    put(&mut configuration_map, "Needs Peeling", ConfigValue::Boolean(true));

    for line in reader.lines() {
        let line = line?.trim().to_string();
        if line.is_empty() || line.starts_with('#') || line.starts_with(';') {
            continue;
        }

        let (key, value) = to_key_value_pair(&line);

        match key.as_str() {
            "FULLNAME" => {
                put(&mut configuration_map, "Full Name", ConfigValue::Text(value));
            }
            "FAVOURITEFRUIT" => {
                put(&mut configuration_map, "Favorite Fruit", ConfigValue::Text(value));
            }
            "NEEDSPEELING" => {
                let parsed_bool = value.to_lowercase().trim() == "true";
                put(&mut configuration_map, "Needs Peeling", ConfigValue::Boolean(parsed_bool));
            }
            "SEEDSREMOVED" => {
                put(&mut configuration_map, "Seeds Removed", ConfigValue::Text(value));
            }
            "OTHERFAMILY" => {
                let list = value.split(',').map(|s| s.trim().to_string()).collect();
                put(&mut configuration_map, "Other Family", ConfigValue::List(list));
            }
            _ => println!("Encountered unexpected key {}={}", key, value),
        }
    }

    let config = Configuration { map: configuration_map };

    for (key, value) in &config.map {
        println!("{}:", key);
        match value {
            ConfigValue::Text(s) => println!("{}", s),
            ConfigValue::Boolean(b) => println!("{}", b),
            ConfigValue::List(l) => {
                let quoted: Vec<String> = l.iter().map(|s| format!("'{}'", s)).collect();
                println!("[{}]", quoted.join(", "));
            }
        }
        println!();
    }

    Ok(())
}

fn to_key_value_pair(line: &str) -> (String, String) {
    let mut parts = line.splitn(2, ' ');
    let key = parts.next().unwrap_or("").to_string();
    let value = parts.next().unwrap_or("").trim().to_string();
    (key, value)
}
