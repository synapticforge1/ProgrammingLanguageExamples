---
[dependencies]
regex = "1.12.2"
---
use regex::Regex;
use std::cell::RefCell;
use std::collections::HashMap;
use std::env;
use std::fs::read_to_string;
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

    if args.len() > 1 {
        if let Ok(content) = read_to_string(&args[1]) {
            for line in content.lines() {
                cfg.parse_line(line);
            }
        }
    }

    cfg.disable_option("needspeeling", None);
    cfg.enable_option("seedsremoved", None);
    cfg.enable_option("numberofbananas", Some("1024".to_string()));
    cfg.enable_option("numberofstrawberries", Some("62000".to_string()));

    println!("{}", cfg.display());
}
