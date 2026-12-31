// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function calculateProduct(numbers: number[]): number {
        let product = 1;
        for (const num of numbers) {
            product *= num;
        }
        return product;
}
    
(function main(): void {
        const numbers: number[] = [1, 2, 3, 4];
        const total: number = numbers.reduce((sum, num) => sum + num, 0);
    
        const product: number = calculateProduct(numbers);
    
        console.log(total);
        console.log(product);
})()
