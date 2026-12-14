// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Adapted from the Rosetta Code Vala solution (GFDL 1.3), updated for GLib only (no libgee in this toolchain). See ATTRIBUTION.md.
struct Triple {
    public int gold;
    public int silver;
    public int bronze;
}

void main() {
    // GLib's HashMap equivalent replaces Gee.HashMap; strings are the keys.
    var olympic_medals = new HashTable<string, Triple?>(str_hash, str_equal);
    string[] order = { "United States", "Soviet Union", "Great Britain", "Germany" };

    olympic_medals["United States"] = Triple() { gold = 1072, silver = 859, bronze = 749 };
    olympic_medals["Soviet Union"] = Triple() { gold = 473, silver = 376, bronze = 355 };
    olympic_medals.insert("Great Britain", Triple() { gold = 246, silver = 276, bronze = 284 });
    olympic_medals.insert("Germany", Triple() { gold = 252, silver = 260, bronze = 270 });

    // a HashTable is unordered, so print in the insertion order
    foreach (var country in order) {
        Triple? t = olympic_medals[country];
        print("%s: Triple(gold=%d, silver=%d, bronze=%d)\n", country, t.gold, t.silver, t.bronze);
    }
}
