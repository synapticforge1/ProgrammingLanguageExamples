// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current Phobos (std.datetime.stopwatch) and the shared test data: the RC bubble and insertion sorts are kept, its heap and built-in sorts are replaced by the quick, radix and shell sorts of the shared output, and the sequences are the shared small ones. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.datetime.stopwatch;

// Fixed-seed LCG instead of random() so every language produces the same sequence.
int[] makeAllOnes(size_t n) {
    auto d = new int[n];
    foreach (ref x; d)
        x = 1;
    return d;
}

int[] makeSorted(size_t n) {
    auto d = new int[n];
    foreach (i, ref x; d)
        x = cast(int)i + 1;
    return d;
}

int[] makeRandom(size_t n) {
    auto d = new int[n];
    uint state = 12345;
    foreach (ref x; d) {
        state = (state * 1103515245u + 12345u) & 0x7fffffffu;
        x = 1 + cast(int)((state >> 8) % cast(uint)(10 * n));
    }
    return d;
}

// BubbleSort:

void bubbleSort(T)(T[] list) {
    for (int i = cast(int)list.length - 1; i > 0; i--)
        for (int j = i - 1; j >= 0; j--)
            if (list[i] < list[j])
                swap(list[i], list[j]);
}

// InsertionSort:

void insertionSort(T)(T[] list) {
    foreach (immutable i, currElem; list) {
        size_t j = i;
        for (; j > 0 && currElem < list[j - 1]; j--)
            list[j] = list[j - 1];
        list[j] = currElem;
    }
}

// QuickSort:

void quickRec(int[] a, int first, int last) {
    if (last - first < 1) return;
    immutable pivot = a[first + (last - first) / 2];
    int left = first, right = last;
    while (left <= right) {
        while (a[left] < pivot) left++;
        while (a[right] > pivot) right--;
        if (left <= right) {
            swap(a[left], a[right]);
            left++; right--;
        }
    }
    if (first < right) quickRec(a, first, right);
    if (left < last) quickRec(a, left, last);
}

void quickSort(int[] a) { quickRec(a, 0, cast(int)a.length - 1); }

// RadixSort:

void radixSort(int[] a) {
    auto output = new int[a.length];
    int max = a[0];
    foreach (v; a[1 .. $])
        if (v > max) max = v;
    for (int exponent = 1; max / exponent > 0; exponent *= 10) {
        int[10] count;
        foreach (v; a) count[(v / exponent) % 10]++;
        foreach (i; 1 .. 10) count[i] += count[i - 1];
        for (int i = cast(int)a.length - 1; i >= 0; i--) {
            immutable t = (a[i] / exponent) % 10;
            output[count[t] - 1] = a[i];
            count[t]--;
        }
        a[] = output[];
    }
}

// ShellSort (Marcin Ciura's gap sequence):

void shellSort(int[] a) {
    static immutable int[8] gaps = [701, 301, 132, 57, 23, 10, 4, 1];
    foreach (gap; gaps) {
        for (size_t i = gap; i < a.length; i++) {
            immutable temp = a[i];
            size_t j = i;
            while (j >= gap && a[j - gap] > temp) {
                a[j] = a[j - gap];
                j -= gap;
            }
            a[j] = temp;
        }
    }
}

void main() {
    static immutable seqNames = ["All Ones", "Ascending", "Random"];
    static immutable sortNames = ["Bubble", "Insert", "Quick", "Radix", "Shell"];
    immutable lengths = [1, 10, 100, 300];

    foreach (n; lengths) {
        foreach (j, seqName; seqNames) {
            foreach (i, sortName; sortNames) {
                int[] data = j == 0 ? makeAllOnes(n) : j == 1 ? makeSorted(n) : makeRandom(n);
                auto sw = StopWatch(AutoStart.yes);
                switch (i) {
                    case 0: data.bubbleSort; break;
                    case 1: data.insertionSort; break;
                    case 2: data.quickSort; break;
                    case 3: data.radixSort; break;
                    default: data.shellSort; break;
                }
                sw.stop();
                long sum = 0;
                foreach (v; data) sum += v;
                writefln("%s %s n=%d sorted=%s sum=%d", seqName, sortName, n,
                         data.isSorted ? "true" : "false", sum);
                stderr.writefln("time %s %s n=%d: %d us", seqName, sortName, n, sw.peek.total!"usecs");
            }
        }
    }
}
