// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void swap(int[] v, int a, int b) {
    int t = v[a];
    v[a] = v[b];
    v[b] = t;
}

int partition(int[] v, int left, int right, int pivot_index) {
    int pivot_value = v[pivot_index];
    swap(v, pivot_index, right);
    int store = left;
    for (int i = left; i < right; i++) {
        if (v[i] < pivot_value) {
            swap(v, store, i);
            store++;
        }
    }
    swap(v, right, store);
    return store;
}

// k-th smallest (0-based); the middle pivot keeps the run deterministic
int select_kth(int[] v, int k) {
    int left = 0, right = v.length - 1;
    while (true) {
        if (left == right) return v[left];
        int pn = partition(v, left, right, (left + right) / 2);
        int dist = pn - left;
        if (dist == k) return v[pn];
        if (k < dist) {
            right = pn - 1;
        } else {
            k -= dist + 1;
            left = pn + 1;
        }
    }
}

void main() {
    int[] v = {9, 8, 7, 6, 5, 0, 1, 2, 3, 4};
    var sb = new StringBuilder("[");
    for (int i = 0; i < 10; i++) {
        int[] c = v.copy();
        if (i > 0) sb.append(", ");
        sb.append(select_kth(c, i).to_string());
    }
    sb.append("]");
    print("%s\n", sb.str);
}
