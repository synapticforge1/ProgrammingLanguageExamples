// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for a self-contained build (the luhn module is written here) and the shared output. See ATTRIBUTION.md.
import std.stdio;
import std.array : appender, join;
import std.conv : to;
import std.regex : matchFirst;
import std.string : strip, toUpper;

// Luhn check (RC's separate "luhn" module, written out here).
bool luhnTest(string s) {
    int sum = 0;
    bool dbl = false;
    foreach_reverse (c; s) {
        int d = c - '0';
        if (dbl) {
            d *= 2;
            if (d > 9) d -= 9;
        }
        sum += d;
        dbl = !dbl;
    }
    return sum % 10 == 0;
}

bool ISINvalidate(string isin) {
    isin = isin.strip.toUpper;

    if (isin.matchFirst(`^[A-Z]{2}[A-Z0-9]{9}\d$`).empty) {
        return false;
    }

    auto sb = appender!string;
    foreach (c; isin[0..12]) {
        sb.put([c].to!int(36).to!string);
    }

    return luhnTest(sb.data);
}

void main() {
    auto isins = [
        "US0378331005",
        "US0373831005",
        "U50378331005",
        "US03378331005",
        "AU0000XVGZA3",
        "AU0000VXGZA3",
        "FR0000988040",
    ];
    string[] shown;
    foreach (isin; isins) {
        shown ~= ISINvalidate(isin) ? "True" : "False";
    }
    writeln("[", shown.join(", "), "]");
}
