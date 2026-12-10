// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Element {
  constructor(public name: string, public population: f64) {}
}

const list: Element[] = [
  new Element("Lagos", 21),
  new Element("Cairo", 15.2),
  new Element("Kinshasa-Brazzaville", 11.3),
  new Element("Greater Johannesburg", 7.55),
  new Element("Mogadishu", 5.85),
  new Element("Khartoum-Omdurman", 4.98),
  new Element("Dar Es Salaam", 4.7),
  new Element("Alexandria", 4.58),
  new Element("Abidjan", 4.4),
  new Element("Casablanca", 3.98),
];

function find(cond: (e: Element) => bool): i32 {
  for (let i = 0; i < list.length; i++) {
    if (cond(list[i])) return i;
  }
  return -1;
}

console.log(find((e: Element): bool => e.name == "Dar Es Salaam").toString());

let i = find((e: Element): bool => e.population < 5);
if (i < 0) console.log("*** not found ***");
else console.log(list[i].name);

i = find((e: Element): bool => e.name.startsWith("A"));
if (i < 0) console.log("*** not found ***");
else console.log(list[i].population.toString());
