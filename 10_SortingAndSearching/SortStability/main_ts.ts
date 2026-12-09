// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main(){
    const countryCity: [string, string][] = [
    ["UK", "London"],
    ["US", "New York"],
    ["US", "Birmingham"],
    ["UK", "Birmingham"],
    ];

    let citySorted = [...countryCity].sort((a, b) => (a[1] < b[1] ? -1 : a[1] > b[1] ? 1 : 0));
    let countrySorted = [...countryCity].sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0));

    console.log("Original:");
    countryCity.forEach(x => {
        console.log(`${x[0]} ${x[1]}`);
    });

    console.log("\nWhen sorted by city:");
    citySorted.forEach(x => {
        console.log(`${x[0]} ${x[1]}`);
    });

    console.log("\nWhen sorted by country:");
    countrySorted.forEach(x => {
        console.log(`${x[0]} ${x[1]}`);
    });
}
).call(this)