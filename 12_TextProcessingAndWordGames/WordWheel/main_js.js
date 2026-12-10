// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
(() => {
    "use strict";

    // ------------------- WORD WHEEL --------------------

    // gridWords :: [String] -> [String] -> [String]
    const gridWords = grid =>
        lexemes => {
            const
                letters = toLower(grid.join("")),
                wheel = sort(letters),
                wSet = new Set(wheel),
                mid = letters[4];

            return lexemes.filter(w => {
                const cs = [...w];

                return 2 < cs.length && cs.every(
                    c => wSet.has(c)
                ) && cs.some(x => mid === x) && (
                    wheelFit(wheel, cs)
                );
            });
        };


    // wheelFit :: [Char] -> [Char] -> Bool
    const wheelFit = (wheel, word) => {
        const go = (ws, cs) =>
            0 === cs.length ? (
                true
            ) : 0 === ws.length ? (
                false
            ) : ws[0] === cs[0] ? (
                go(ws.slice(1), cs.slice(1))
            ) : go(ws.slice(1), cs);

        return go(wheel, sort(word));
    };


    // ---------------------- TEST -----------------------
    // main :: IO ()
    const main = () => {
        const found = gridWords(["NDE", "OKG", "ELW"])(
            lines(readFile("rsc/unixdict.txt"))
        ).filter(w => w.length < 10);
        return `Found ${found.length} words:\n` + found.join("\n");
    };


    // ---------------- GENERIC FUNCTIONS ----------------

    // lines :: String -> [String]
    const lines = s =>
        // A list of strings derived from a single string
        // which is delimited by \n or by \r\n or \r.
        Boolean(s.length) ? (
            s.split(/\r\n|\n|\r/u)
        ) : [];


    // readFile :: FilePath -> IO String
    const readFile = fp =>
        // The contents of a text file at the given file path.
        require("fs").readFileSync(fp, "utf8");


    // sort :: Ord a => [a] -> [a]
    const sort = xs =>
        Array.from(xs).sort();


    // toLower :: String -> String
    const toLower = s =>
        // Lower-case version of string.
        s.toLocaleLowerCase();


    // MAIN ---
    console.log(main());
})();
