---
[dependencies]
---
// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct City {
    name: String,
    population: f64,
}

fn main() {
    // The data source from your Python script
    let cities = vec![
        City { name: String::from("Lagos"),                population: 21.0  },
        City { name: String::from("Cairo"),                population: 15.2  },
        City { name: String::from("Kinshasa-Brazzaville"), population: 11.3  },
        City { name: String::from("Greater Johannesburg"), population:  7.55 },
        City { name: String::from("Mogadishu"),            population:  5.85 },
        City { name: String::from("Khartoum-Omdurman"),    population:  4.98 },
        City { name: String::from("Dar Es Salaam"),        population:  4.7  },
        City { name: String::from("Alexandria"),           population:  4.58 },
        City { name: String::from("Abidjan"),              population:  4.4  },
        City { name: String::from("Casablanca"),           population:  3.98 },
    ];

    // 1. Find the index of "Dar Es Salaam"
    // .position() returns an Option<usize>. 'if let' unwraps it safely.
    if let Some(index) = cities.iter().position(|c| c.name == "Dar Es Salaam") {
        println!("{}", index);
    }

    // 2. Find the first name with population < 5
    // .find() returns an Option<&City>.
    if let Some(city) = cities.iter().find(|c| c.population < 5.0) {
        println!("{}", city.name);
    }

    // 3. Find the first population where the name starts with 'A'
    if let Some(city) = cities.iter().find(|c| c.name.starts_with('A')) {
        println!("{}", city.population);
    }
}
