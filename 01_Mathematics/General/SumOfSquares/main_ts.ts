(function main(): void {
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + x * x, 0));
        // or
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + Math.pow(x, 2), 0));
        // or
        console.log([1, 2, 3, 4, 5].reduce((sum, x) => sum + Math.pow(x, 2), 0));
})() 