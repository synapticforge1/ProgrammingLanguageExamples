// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER: u32 = 1_390_000;

#[derive(Clone, Copy, Debug)]
enum Planet {
    Mercury,
    Venus,
    Earth,
    Mars,
}

struct SolarSystem {
    planets: Vec<Planet>, // private by default; no prefix needed
}

impl SolarSystem {
    fn planet_count(&self) -> usize {
        self.planets.len()
    }

    fn show_sun_diameter(&self) {
        println!("use: The diameter of the sun is approximately {} km", SOLAR_DIAMETER);
    }
}

fn line(kind: &str, rule: &str) {
    println!("{}: {}", kind, rule);
}

fn main() {
    let solar_system = SolarSystem { planets: vec![Planet::Mercury, Planet::Venus, Planet::Earth, Planet::Mars] };
    println!("Naming conventions: Rust");
    line("module", "snake_case modules and crates (solar_system); files match the module");
    line("type", "UpperCamelCase for structs, enums, traits (SolarSystem, Planet); enum variants too (Mercury)");
    line("function", "snake_case for functions and methods (show_sun_diameter, planet_count)");
    line("variable", "snake_case (solar_system)");
    line("constant", "SCREAMING_SNAKE_CASE for const and static (SOLAR_DIAMETER); rustc warns about violations");
    line("private", "no prefix: items are private unless marked pub (planets); a leading _ silences an unused warning");
    println!("use: {} planets, home is {:?}", solar_system.planet_count(), solar_system.planets[2]);
    solar_system.show_sun_diameter();
}
