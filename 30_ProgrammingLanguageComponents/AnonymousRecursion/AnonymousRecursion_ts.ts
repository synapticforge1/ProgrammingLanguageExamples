#! deno run
function fib(n: number): number | null {
        function actualFib(n: number): number {
            if (n < 2) {
                return n;
            } else {
                return actualFib(n - 1) + actualFib(n - 2);
            }
        }
        if (n < 0) {
            return null;
        } else {
            return actualFib(n);
        }
    }
    
    function main() {
        console.log(`Fib(-1) = ${fib(-1)}`);
        console.log(`Fib(0) = ${fib(0)}`);
        console.log(`Fib(1) = ${fib(1)}`);
        console.log(`Fib(2) = ${fib(2)}`);
        console.log(`Fib(3) = ${fib(3)}`);
        console.log(`Fib(4) = ${fib(4)}`);
        console.log(`Fib(5) = ${fib(5)}`);
        console.log(`Fib(10) = ${fib(10)}`);
    }
    
    main();
    
    
    