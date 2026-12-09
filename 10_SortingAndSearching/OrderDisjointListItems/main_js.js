// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
(() => {
    "use strict";

    // ------------ ORDER DISJOINT LIST ITEMS ------------

    // disjointOrder :: [String] -> [String] -> [String]
    const disjointOrder = ms =>
        ns => zipWith(
            a => b => [...a, b]
        )(
            segments(ms)(ns)
        )(
            ns.concat("")
        )
        .flat();


    // segments :: [String] -> [String] -> [String]
    const segments = ms =>
        ns => {
            const dct = ms.reduce((a, x) => {
                const
                    wds = a.words,
                    found = wds.indexOf(x) !== -1;

                return {
                    parts: [
                        ...a.parts,
                        ...(found ? [a.current] : [])
                    ],
                    current: found ? [] : [...a.current, x],
                    words: found ? deleteFirst(x)(wds) : wds
                };
            }, {
                words: ns,
                parts: [],
                current: []
            });

            return [...dct.parts, dct.current];
        };


    // ---------------------- TEST -----------------------
    // whitespace-separated words if the text has a space, else single characters
    const toks = s => s.includes(" ") ? s.split(/\s+/u).filter(w => w !== "") : [...s];

    const main = () =>
        [
            ["the cat sat on the mat", "mat cat"], ["the cat sat on the mat", "cat mat"],
            ["ABCABCABC", "CACA"], ["ABCABDABE", "EADA"], ["AB", "B"], ["AB", "BA"], ["ABBA", "BA"],
            ["", ""], ["A", "A"], ["AB", ""], ["ABBA", "AB"], ["ABAB", "AB"], ["ABAB", "BABA"],
            ["ABCCBA", "ACAC"], ["ABCCBA", "CACA"]
        ].map(([m, n]) => {
            const
                ms = toks(m),
                ns = toks(n),
                // the empty-string padding the algorithm appends is not a data item
                res = disjointOrder(ms)(ns).filter(w => w !== "");

            return `Data M: ${("'" + unwords(ms) + "'").padEnd(24)} ` +
                `Order N: ${("'" + unwords(ns) + "'").padEnd(9)} -> M' '${unwords(res)}'`;
        })
        .join("\n");


    // ---------------- GENERIC FUNCTIONS ----------------

    // deleteFirst :: a -> [a] -> [a]
    const deleteFirst = x => {
        const go = xs => Boolean(xs.length) ? (
            x === xs[0] ? (
                xs.slice(1)
            ) : [xs[0]].concat(go(xs.slice(1)))
        ) : [];

        return go;
    };


    // unwords :: [String] -> String
    const unwords = xs =>
        // A space-separated string derived
        // from a list of words.
        xs.join(" ");


    // zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
    const zipWith = f =>
        // A list constructed by zipping with a
        // custom function, rather than with the
        // default tuple constructor.
        xs => ys => xs.map(
            (x, i) => f(x)(ys[i])
        ).slice(
            0, Math.min(xs.length, ys.length)
        );


    // MAIN ---
    console.log(main());
})();
