function horner(coeffs: number[], x: number): number {
        let acc = 0;
        for (let i = coeffs.length - 1; i >= 0; i--) {
            acc = acc * x + coeffs[i];
        }
        return acc;
}
    
(function main() {
        console.log(horner([-19, 7, -4, 6], 3));
})();
    
    