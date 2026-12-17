// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using GLib;

string sparkline(double[] numbers, out double mn, out double mx) {
    string[] bar = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" };
    mn = numbers[0];
    mx = numbers[0];
    foreach (var n in numbers) {
        if (n < mn) mn = n;
        if (n > mx) mx = n;
    }
    double extent = mx - mn;
    var sp = new StringBuilder();
    foreach (var n in numbers) {
        int i = (int) ((n - mn) / extent * bar.length);
        if (i > bar.length - 1) i = bar.length - 1;
        sp.append(bar[i]);
    }
    return sp.str;
}

void main() {
    string[] lines = { "0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
                       "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 " };
    foreach (var line in lines) {
        print("\nNumbers: %s\n", line);
        double[] numbers = {};
        foreach (var tok in line.replace(",", " ").split(" ")) {
            if (tok != "") numbers += double.parse(tok);
        }
        double mn, mx;
        var sp = sparkline(numbers, out mn, out mx);
        print("  min: %f; max: %f\n", mn, mx);
        print("  %s\n", sp);
    }
}
