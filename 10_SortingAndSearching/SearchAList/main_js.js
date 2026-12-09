// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const haystack = ['Zig', 'Zag', 'Wally', 'Ronald', 'Bush', 'Krusty', 'Charlie', 'Bush', 'Bozo'];
const needles = ['Washington', 'Bush'];

for (const needle of needles) {
    try {
        const idx = haystack.indexOf(needle);
        if (idx == -1)
            throw needle + " is not in haystack";
        else
            console.log(idx + " " + needle);
    } catch (msg) {
        console.log(msg);
    }
}
