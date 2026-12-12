// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated to print the shared output (the lists and total_water). See ATTRIBUTION.md.
import std.stdio;
import std.algorithm : max, min;
import std.conv : to;
import std.array : join;
import std.algorithm : map;

string list(const int[] a) {
    return "[" ~ a.map!(v => v.to!string).join(", ") ~ "]";
}

// The Rosetta Code method: drain the towers layer by layer and count the water units.
int waterUnits(int[] tea) {
    int rht, wu, bof;
    do {
        for (rht = cast(int) tea.length - 1; rht >= 0; rht--) {
            if (tea[rht] > 0) {
                break;
            }
        }

        if (rht < 0) {
            break;
        }

        bof = 0;
        for (int col = 0; col <= rht; col++) {
            if (tea[col] > 0) {
                tea[col] -= 1; bof += 1;
            } else if (bof > 0) {
                wu++;
            }
        }
        if (bof < 2) {
            break;
        }
    } while (true);
    return wu;
}

void main() {
    int[][] tba = [
        [ 1, 5, 3, 7, 2 ],
        [ 5, 3, 7, 2, 6, 4, 5, 9, 1, 2 ],
        [ 2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1 ],
        [ 5, 5, 5, 5 ],
        [ 5, 6, 7, 8 ],
        [ 8, 7, 7, 6 ],
        [ 6, 7, 10, 7, 6 ]
    ];

    foreach (tea; tba) {
        immutable n = tea.length;
        auto hl = new int[n];
        auto hr = new int[n];
        auto wl = new int[n];
        foreach (i; 0 .. n) {
            foreach (k; 0 .. i) hl[i] = max(hl[i], tea[k]);
            foreach (k; i + 1 .. n) hr[i] = max(hr[i], tea[k]);
            wl[i] = max(min(hl[i], hr[i]) - tea[i], 0);
        }
        writeln("highest_left:   ", list(hl));
        writeln("highest_right:  ", list(hr));
        writeln("water_level:    ", list(wl));
        writeln("tower_level:    ", list(tea));
        writeln("total_water:    ", waterUnits(tea.dup));
        writeln();
    }
}
