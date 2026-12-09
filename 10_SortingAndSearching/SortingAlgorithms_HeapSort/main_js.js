// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sift_down(a, start, last) {
    let root = start;
    while (((root * 2) + 1) <= last) {
        const child = (root * 2) + 1;
        let target = root;
        if (a[target] < a[child]) {
            target = child;
        }
        if (((child + 1) <= last) && (a[target] < a[child + 1])) {
            target = child + 1;
        }
        if (target == root) {
            return;
        }
        {
            const swap_t = a[root];
            a[root] = a[target];
            a[target] = swap_t;
        }
        root = target;
    }
}

function heap_sort(a, n) {
    let start = Math.trunc((n - 2) / 2);
    while (start >= 0) {
        sift_down(a, start, n - 1);
        start = start - 1;
    }
    let last = n - 1;
    while (last > 0) {
        {
            const swap_t = a[0];
            a[0] = a[last];
            a[last] = swap_t;
        }
        last = last - 1;
        sift_down(a, 0, last);
    }
}

const a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n = a.length;
console.log(a.join(" "));
heap_sort(a, n);
console.log(a.join(" "));
