// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sift_down(a: number[], start: number, last: number): void {
    let root: number = start;
    while (((root * 2) + 1) <= last) {
        const child: number = (root * 2) + 1;
        let target: number = root;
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
            const swap_t: number = a[root];
            a[root] = a[target];
            a[target] = swap_t;
        }
        root = target;
    }
}

function heap_sort(a: number[], n: number): void {
    let start: number = Math.trunc((n - 2) / 2);
    while (start >= 0) {
        sift_down(a, start, n - 1);
        start = start - 1;
    }
    let last: number = n - 1;
    while (last > 0) {
        {
            const swap_t: number = a[0];
            a[0] = a[last];
            a[last] = swap_t;
        }
        last = last - 1;
        sift_down(a, 0, last);
    }
}

const a: number[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
const n: number = a.length;
console.log(a.join(" "));
heap_sort(a, n);
console.log(a.join(" "));
