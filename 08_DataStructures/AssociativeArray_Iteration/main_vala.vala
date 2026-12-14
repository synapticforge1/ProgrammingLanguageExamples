// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Adapted from the Rosetta Code Vala solution (GFDL 1.3), updated for GLib only (libgee is not installed) and the shared test data. See ATTRIBUTION.md.
void main() {
    // declare HashTable (GLib); its order is unspecified, so the insertion order is kept apart
    var map = new HashTable<string, int>(str_hash, str_equal);
    string[] order = { "hello", "world", "!" };

    // set 3 entries
    map["hello"] = 13;
    map["world"] = 31;
    map["!"] = 71;

    // iterate over (key,value) pairs
    foreach (string key in order) {
        stdout.printf("key = %s, value = %d\n", key, map[key]);
    }

    // iterate over keys
    foreach (string key in order) {
        stdout.printf("key = %s\n", key);
    }
    foreach (string key in order) {
        stdout.printf("key = %s\n", key);
    }

    // iterate over values
    foreach (string key in order) {
        stdout.printf("value = %d\n", map[key]);
    }
}
