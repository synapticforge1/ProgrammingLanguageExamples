// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void bubble_sort(int[] a) {
    int n = a.length;
    while (n != 0) {
        int n2 = 0;
        for (int i = 1; i < n; i++) {
            if (a[i - 1] > a[i]) {
                int t = a[i];
                a[i] = a[i - 1];
                a[i - 1] = t;
                n2 = i;
            }
        }
        n = n2;
    }
}

void insertion_sort(int[] a) {
    for (int index = 1; index < a.length; index++) {
        int value = a[index];
        int sub = index - 1;
        while (sub >= 0 && a[sub] > value) {
            a[sub + 1] = a[sub];
            sub--;
        }
        a[sub + 1] = value;
    }
}

void quick_rec(int[] a, int first, int last) {
    if (last - first < 1) return;
    int pivot = a[first + (last - first) / 2];
    int left = first, right = last;
    while (left <= right) {
        while (a[left] < pivot) left++;
        while (a[right] > pivot) right--;
        if (left <= right) {
            int t = a[left];
            a[left] = a[right];
            a[right] = t;
            left++;
            right--;
        }
    }
    if (first < right) quick_rec(a, first, right);
    if (left < last) quick_rec(a, left, last);
}

void quick_sort(int[] a) {
    quick_rec(a, 0, a.length - 1);
}

void radix_sort(int[] a) {
    int max = a[0];
    foreach (int v in a) if (v > max) max = v;
    for (int exponent = 1; max / exponent > 0; exponent *= 10) {
        int[] output = new int[a.length];
        int[] count = new int[10];
        for (int i = 0; i < a.length; i++) count[(a[i] / exponent) % 10]++;
        for (int i = 1; i <= 9; i++) count[i] += count[i - 1];
        for (int i = a.length - 1; i >= 0; i--) {
            int t = (a[i] / exponent) % 10;
            output[count[t] - 1] = a[i];
            count[t]--;
        }
        for (int i = 0; i < a.length; i++) a[i] = output[i];
    }
}

void shell_sort(int[] a) {
    int[] gaps = {701, 301, 132, 57, 23, 10, 4, 1}; // Marcin Ciura's gap sequence
    foreach (int gap in gaps) {
        for (int i = gap; i < a.length; i++) {
            int temp = a[i];
            int j = i;
            while (j >= gap && a[j - gap] > temp) {
                a[j] = a[j - gap];
                j -= gap;
            }
            a[j] = temp;
        }
    }
}

// Fixed-seed LCG so every language produces the same sequence
int[] make_seq(int kind, int n) {
    int[] r = new int[n];
    uint32 state = 12345;
    for (int i = 0; i < n; i++) {
        if (kind == 0) {
            r[i] = 1;
        } else if (kind == 1) {
            r[i] = i + 1;
        } else {
            state = (state * 1103515245 + 12345) & 0x7fffffff;
            r[i] = 1 + (int) ((state >> 8) % (uint32) (10 * n));
        }
    }
    return r;
}

void main() {
    string[] sort_titles = {"Bubble", "Insert", "Quick", "Radix", "Shell"};
    string[] seq_titles = {"All Ones", "Ascending", "Random"};
    int[] lengths = {1, 10, 100, 300};
    foreach (int n in lengths) {
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 5; j++) {
                int[] a = make_seq(i, n);
                int64 start = GLib.get_monotonic_time();
                switch (j) {
                case 0: bubble_sort(a); break;
                case 1: insertion_sort(a); break;
                case 2: quick_sort(a); break;
                case 3: radix_sort(a); break;
                default: shell_sort(a); break;
                }
                int64 micros = GLib.get_monotonic_time() - start;
                bool ok = true;
                int64 sum = 0;
                for (int k = 0; k < a.length; k++) {
                    if (k > 0 && a[k - 1] > a[k]) ok = false;
                    sum += a[k];
                }
                print("%s %s n=%d sorted=%s sum=%lld\n", seq_titles[i], sort_titles[j], n, ok ? "true" : "false", sum);
                printerr("time %s %s n=%d: %lld us\n", seq_titles[i], sort_titles[j], n, micros);
            }
        }
    }
}
