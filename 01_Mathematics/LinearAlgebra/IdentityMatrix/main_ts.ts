// idMatrix :: (n: number) => number[][]
function Identity_Matrix_n5(n: number): number[][] {
        const eq = (x: number) => (y: number) => x === y ? 1 : 0;
        const xs = Array.from({ length: n }, (_, i) => i);
        return xs.map(x => xs.map(eq(x)));
}
    
    // MAIN
(function main() {
        // Identity matrix of dimension five,
        // by two different routes.
        [Identity_Matrix_n5].forEach(f => {
            console.log(
                '\n' + f.name + ':',
                '\n\n[' + f(5).map(row => row.join(', ')).join(']\n[') + ']',
            );
        });
})();
    
    