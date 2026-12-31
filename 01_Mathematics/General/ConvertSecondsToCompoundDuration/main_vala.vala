// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string seconds2string(uint64 seconds) {
    uint64[] coeff = { 604800, 86400, 3600, 60, 1 };
    string[] units = { "wk", "d", "hr", "min", "sec" };
    var sb = new StringBuilder();
    for (int i = 0; i < 5; i++) {
        uint64 value = seconds / coeff[i];
        seconds = seconds % coeff[i];
        if (value != 0) {
            if (sb.len > 0) sb.append(", ");
            sb.append("%llu %s".printf(value, units[i]));
        }
    }
    return sb.str;
}

void main() {
    uint64[] tests = { 7259, 86400, 6000000 };
    foreach (uint64 s in tests) {
        print("%7llu sec = %s\n", s, seconds2string(s));
    }
}
