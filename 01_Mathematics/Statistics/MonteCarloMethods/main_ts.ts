function hypot(x: number, y: number): number {
        return Math.sqrt(x * x + y * y);
}
    
(function main(): void {
        let throws = 1000;
        console.log(4.0 * Array.from({ length: throws }, () => 
            hypot(Math.random() * 2 - 1, Math.random() * 2 - 1) < 1 ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws);

        throws = 1000000;
        console.log(4.0 * Array.from({ length: throws }, () => 
            hypot(Math.random() * 2 - 1, Math.random() * 2 - 1) < 1 ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws);

        throws = 100000000;
        console.log(4.0 * Array.from({ length: throws }, () => 
            hypot(Math.random() * 2 - 1, Math.random() * 2 - 1) < 1 ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws);
})();