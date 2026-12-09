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