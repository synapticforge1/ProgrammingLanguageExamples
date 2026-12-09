function runner(): void {
    const arr: string[] = new Array(1000000);
    for (let i = 1; i <= 1000000; i++) {
        // Pre-filling the array is much faster than string addition
        arr[i - 1] = i.toString();
    }
    // join() is highly optimized in V8 (Node.js engine)
    const output = arr.join(' ') + ' ';
    console.log(output);
}

(function main(): void {
    const start = performance.now();
    runner();
    const end = performance.now();
    console.log(`${(end - start)} milli-s`);
})();