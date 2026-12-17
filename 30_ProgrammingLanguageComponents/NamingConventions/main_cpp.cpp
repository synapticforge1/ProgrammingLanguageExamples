// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <array>
#include <iostream>
#include <string>

constexpr int solar_diameter = 1390000;

namespace solar_system {

enum class Planet { Mercury, Venus, Earth, Mars };

class SolarSystem {
public:
    int diameter() const { return solar_diameter; }
    std::string home_name() const { return planet_names_[static_cast<int>(home_)]; }
    int planet_count() const { return static_cast<int>(planet_names_.size()); }
private:
    std::array<std::string, 4> planet_names_{"Mercury", "Venus", "Earth", "Mars"};
    Planet home_ = Planet::Earth;
};

}  // namespace solar_system

static void line(const std::string& kind, const std::string& rule) { std::cout << kind << ": " << rule << "\n"; }

int main() {
    solar_system::SolarSystem system;
    std::cout << "Naming conventions: C++\n";
    line("module", "namespaces and files in lower_snake_case (solar_system, solar_system.hpp)");
    line("type", "PascalCase classes and enums (SolarSystem, Planet); the standard library uses snake_case (std::string)");
    line("function", "lower_snake_case (diameter, home_name); the standard library is the model");
    line("variable", "lower_snake_case (planet_count)");
    line("constant", "constexpr in snake_case (solar_diameter); macros stay UPPER_SNAKE_CASE");
    line("private", "a trailing underscore on data members (planet_names_)");
    std::cout << "use: " << system.planet_count() << " planets, home is " << system.home_name() << "\n";
    std::cout << "use: The diameter of the sun is approximately " << system.diameter() << " km\n";
}
