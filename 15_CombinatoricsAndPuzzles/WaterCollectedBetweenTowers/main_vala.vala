// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string list(int[] a) {
    var sb = new StringBuilder("[");
    for (int i = 0; i < a.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(a[i].to_string());
    }
    sb.append("]");
    return sb.str;
}

int water_collected(int[] tower) {
    int n = tower.length;
    int[] highest_left = new int[n];
    int[] highest_right = new int[n];
    int[] water_level = new int[n];
    int total = 0;
    for (int i = 1; i < n; i++) highest_left[i] = int.max(highest_left[i - 1], tower[i - 1]);
    for (int i = n - 2; i >= 0; i--) highest_right[i] = int.max(highest_right[i + 1], tower[i + 1]);
    for (int i = 0; i < n; i++) {
        water_level[i] = int.max(int.min(highest_left[i], highest_right[i]) - tower[i], 0);
        total += water_level[i];
    }
    print("highest_left:   %s\n", list(highest_left));
    print("highest_right:  %s\n", list(highest_right));
    print("water_level:    %s\n", list(water_level));
    print("tower_level:    %s\n", list(tower));
    print("total_water:    %d\n\n", total);
    return total;
}

void main() {
    water_collected({1, 5, 3, 7, 2});
    water_collected({5, 3, 7, 2, 6, 4, 5, 9, 1, 2});
    water_collected({2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1});
    water_collected({5, 5, 5, 5});
    water_collected({5, 6, 7, 8});
    water_collected({8, 7, 7, 6});
    water_collected({6, 7, 10, 7, 6});
}
