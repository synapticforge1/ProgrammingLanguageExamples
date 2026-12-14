// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::collections::map;

struct Triple { int gold; int silver; int bronze; }

fn void main() {
    HashMap{String, Triple} olympic_medals;
    olympic_medals.init(mem);
    defer olympic_medals.free();

    olympic_medals.set("United States", { 1072, 859, 749 });
    olympic_medals.set("Soviet Union", { 473, 376, 355 });
    olympic_medals.set("Great Britain", { 246, 276, 284 });
    olympic_medals.set("Germany", { 252, 260, 270 });

    // a hash map is unordered, so print in the insertion order
    String[4] order = { "United States", "Soviet Union", "Great Britain", "Germany" };
    foreach (country : order) {
        Triple t = olympic_medals.get(country)!!;
        io::printfn("%s: Triple(gold=%d, silver=%d, bronze=%d)", country, t.gold, t.silver, t.bronze);
    }
}
