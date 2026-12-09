// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
(() => {
    'use strict';

    // <= is already defined for lists in JS (arrays compare via their string form)

    // compare :: [a] -> [a] -> Bool
    const compare = (xs, ys) => xs <= ys;

    const lists = [
        [1, 2, 3, 4, 5],
        [1, 2, 1, 5, 2, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 3, 2],
        [1, 2, 0, 4, 4, 0, 0, 0],
        [1, 2, 0, 4, 4, 1, 0, 0],
    ];
    lists.forEach((l, i) => console.log(`list${i + 1} : [${l.join(", ")}]`));
    console.log("");
    for (let i = 0; i + 1 < lists.length; i++) {
        // a > b  <=>  not (a <= b)
        console.log(`list${i + 1} > list${i + 2} = ${compare(lists[i], lists[i + 1]) ? "False" : "True"}`);
    }
})();
