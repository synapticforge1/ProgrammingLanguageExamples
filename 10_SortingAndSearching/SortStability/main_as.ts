// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class CountryCity {
  constructor(public country: string, public city: string, public pos: i32) {}
}

function cmp(a: string, b: string): i32 {
  return a < b ? -1 : a > b ? 1 : 0;
}

// The sort is not assumed stable, so each record carries its original position
// and the comparators break ties with it, which makes the sort stable.
function sortRecords(items: CountryCity[], byCity: bool): void {
  for (let i = 1; i < items.length; i++) {
    const key = items[i];
    let j = i - 1;
    while (j >= 0) {
      const x = items[j];
      let c = byCity ? cmp(x.city, key.city) : cmp(x.country, key.country);
      if (c == 0) c = x.pos - key.pos;
      if (c <= 0) break;
      items[j + 1] = x;
      j--;
    }
    items[j + 1] = key;
  }
}

function show(items: CountryCity[]): void {
  for (let i = 0; i < items.length; i++) {
    console.log(items[i].country + " " + items[i].city);
  }
}

const countryCity: CountryCity[] = [
  new CountryCity("UK", "London", 0),
  new CountryCity("US", "New York", 1),
  new CountryCity("US", "Birmingham", 2),
  new CountryCity("UK", "Birmingham", 3),
];
const citySorted = countryCity.slice();
sortRecords(citySorted, true);
const countrySorted = countryCity.slice();
sortRecords(countrySorted, false);

console.log("Original:");
show(countryCity);
console.log("\nWhen sorted by city:");
show(citySorted);
console.log("\nWhen sorted by country:");
show(countrySorted);
