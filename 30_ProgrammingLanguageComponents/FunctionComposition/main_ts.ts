// compose (<<<) :: (b -> c) -> (a -> b) -> a -> c
function compose<A, B, C>(g: (b: B) => C, f: (a: A) => B): (a: A) => C {
    // Right to left function composition.
    return (x: A) => g(f(x));
}

// GENERIC FUNCTIONS ---------------------------------------

// zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
function zipWith<A, B, C>(f: (a: A, b: B) => C): (xs: A[]) => (ys: B[]) => C[] {
    // A list constructed by zipping with a
    // custom function, rather than with the
    // default tuple constructor.
    return (xs: A[]) => (ys: B[]) => 
        xs.map((x, i) => f(x, ys[i]));
}

// main :: IO ()
(function main(): void {
    // Test
    console.log(
        zipWith(compose)(
            [Math.sin, Math.cos, (x: number) => Math.pow(x, 3)]
        )([Math.asin, Math.acos, (x: number) => Math.pow(x, 1/3)])
        .map(f => f(0.5))
    );
}).call()