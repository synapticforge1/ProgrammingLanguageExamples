// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
(() => {
    // GENERIC FUNCTIONS ----------------------------------

    // bind ::  [a] -> (a -> [b]) -> [b]
    const bind = xs => f => xs.flatMap(f);

    // foldr :: (a -> b -> b) -> b -> [a] -> b
    const foldr = f => a => xs =>
        xs.reduceRight((a, x) => f(x)(a), a);

    // n-ary Cartesian product of a list of lists.

    // cartProdN :: [[a]] -> [[a]]
    const cartProdN = foldr(
        xs => as =>
        bind(xs)(
            a => bind(as)(
                x => [
                    [a].concat(x)
                ]
            )
        )
    )([
        []
    ]);

    // show :: a -> String  (JSON with ", " between items, like the other languages)
    const show = x => JSON.stringify(x).replace(/,/g, ', ');

    // TEST -------------------------------------------
    const cases = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]]
    ];
    for (const c of cases) {
        console.log(c.map(show).join(' x '));
        console.log(show(cartProdN(c)));
        console.log('');
    }
})();
