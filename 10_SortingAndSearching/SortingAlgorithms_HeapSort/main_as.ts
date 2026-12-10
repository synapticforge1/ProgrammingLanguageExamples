// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sift_down(a: i32[], start: i32, last: i32): void {
    let root: i32 = start;
    while (root * 2 + 1 <= last) {
        const child: i32 = root * 2 + 1;
        let target: i32 = root;
        if (a[target] < a[child]) {
            target = child;
        }
        if (child + 1 <= last && a[target] < a[child + 1]) {
            target = child + 1;
        }
        if (target == root) {
            return;
        }
        const t: i32 = a[root];
        a[root] = a[target];
        a[target] = t;
        root = target;
    }
}

function heap_sort(a: i32[]): void {
    const n: i32 = a.length;
    let start: i32 = (n - 2) / 2;
    while (start >= 0) {
        sift_down(a, start, n - 1);
        start = start - 1;
    }
    let last: i32 = n - 1;
    while (last > 0) {
        const t: i32 = a[0];
        a[0] = a[last];
        a[last] = t;
        last = last - 1;
        sift_down(a, 0, last);
    }
}

const a: i32[] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
heap_sort(a);
console.log(a.join(" "));
