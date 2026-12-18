---
[dependencies]
regex = "1.12.2"
---
// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: with no argument it reads rsc/config.txt (the task's file), so verify needs no arguments.
// Changed (D82): copies the file into a fresh work_rs/ folder, updates it there in place, prints it back and removes work_rs/ (retries removal: Windows can briefly hold a deleted file).
use regex::Regex;
use std::cell::RefCell;
use std::collections::HashMap;
use std::env;
use std::fs::{self, read_to_string};
use std::path::Path;
use std::thread::sleep;
use std::time::Duration;
use std::rc::Rc;

const DISABLED_PREFIX: &str = ";";

#[derive(Debug)]
struct OptionData {
    name: String,
    value: Option<String>,
    disabled: bool,
    disabled_prefix: String,
}

impl OptionData {
    fn to_string(&self) -> String {
        let disabled_str = if self.disabled {
            format!("{} ", self.disabled_prefix)
        } else {
            "".to_string()
        };
        let value_str = match &self.value {
            Some(v) => format!(" {}", v),
            None => "".to_string(),
        };
        format!("{}{}{}", disabled_str, self.name, value_str)
    }
}

// We use Rc<RefCell<>> to allow multiple references (contents list + hashmap)
// to the same mutable OptionData.
enum ConfigItem {
    RawLine(String),
    Opt(Rc<RefCell<OptionData>>),
}

struct Config {
    disabled_prefix: String,
    contents: Vec<ConfigItem>,
    options: HashMap<String, Rc<RefCell<OptionData>>>,
}

impl Config {
    fn new(disabled_prefix: &str) -> Self {
        Self {
            disabled_prefix: disabled_prefix.to_string(),
            contents: Vec::new(),
            options: HashMap::new(),
        }
    }

    fn parse_line(&mut self, line: &str) {
        let re_pattern = format!(
            r"^\s*(?P<disabled>{}+)?\s*(?P<name>\w+)(?:\s+(?P<value>.+?))?\s*$",
            regex::escape(&self.disabled_prefix)
        );
        let re = Regex::new(&re_pattern).unwrap();

        let clean_line: String = line
            .trim()
            .chars()
            .filter(|c| c.is_ascii_graphic() || c.is_ascii_whitespace())
            .collect();

        if let Some(caps) = re.captures(&clean_line) {
            let name = caps.name("name").unwrap().as_str().to_uppercase();
            if !self.options.contains_key(&name) {
                let value = caps.name("value").map(|m| m.as_str().to_string());
                let disabled = caps.name("disabled").is_some();
                self.add_option(&name, value, disabled);
            }
        } else if !clean_line.starts_with(&self.disabled_prefix) {
            self.contents
                .push(ConfigItem::RawLine(line.trim_end().to_string()));
        }
    }

    fn add_option(
        &mut self,
        name: &str,
        value: Option<String>,
        disabled: bool,
    ) -> Rc<RefCell<OptionData>> {
        let name_upper = name.to_uppercase();
        let opt = Rc::new(RefCell::new(OptionData {
            name: name_upper.clone(),
            value,
            disabled,
            disabled_prefix: self.disabled_prefix.clone(),
        }));
        self.options.insert(name_upper, Rc::clone(&opt));
        self.contents.push(ConfigItem::Opt(Rc::clone(&opt)));
        opt
    }

    fn set_option(&mut self, name: &str, value: Option<String>, disabled: bool) {
        let name_upper = name.to_uppercase();
        if let Some(opt) = self.options.get(&name_upper) {
            let mut data = opt.borrow_mut();
            data.value = value;
            data.disabled = disabled;
        } else {
            self.add_option(&name_upper, value, disabled);
        }
    }

    fn enable_option(&mut self, name: &str, value: Option<String>) {
        self.set_option(name, value, false);
    }

    fn disable_option(&mut self, name: &str, value: Option<String>) {
        self.set_option(name, value, true);
    }

    fn display(&self) -> String {
        self.contents
            .iter()
            .map(|item| match item {
                ConfigItem::RawLine(s) => s.clone(),
                ConfigItem::Opt(o) => o.borrow().to_string(),
            })
            .collect::<Vec<_>>()
            .join("\n")
    }
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let mut cfg = Config::new(DISABLED_PREFIX);

    let source = if args.len() > 1 { args[1].as_str() } else { "rsc/config.txt" };
    remove_work();
    fs::create_dir_all(WORK).unwrap();
    let path = format!("{}/config.txt", WORK);
    fs::copy(source, &path).unwrap();
    if let Ok(content) = read_to_string(&path) {
        for line in content.lines() {
            cfg.parse_line(line);
        }
    }

    cfg.disable_option("needspeeling", None);
    cfg.enable_option("seedsremoved", None);
    cfg.enable_option("numberofbananas", Some("1024".to_string()));
    cfg.enable_option("numberofstrawberries", Some("62000".to_string()));

    fs::write(&path, format!("{}\n", cfg.display())).unwrap();
    print!("{}", read_to_string(&path).unwrap());
    remove_work();
}

const WORK: &str = "work_rs";

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
fn remove_work() {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(WORK);
        if !Path::new(WORK).try_exists().unwrap_or(true) {
            return;
        }
        sleep(Duration::from_millis(20));
    }
    fs::remove_dir_all(WORK).expect("cannot remove work_rs");
}
