// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// JavaScript's metaprogramming: Proxy and Reflect (intercept property access) and tagged template literals
// (a function receives the literal pieces and the values and builds the result).
const handler = {
  get(target, prop, receiver) {
    if (prop in target) return Reflect.get(target, prop, receiver);
    if (typeof prop === "string" && prop.startsWith("times")) return (x) => x * Number(prop.slice(5));
    return `no such property: ${String(prop)}`;
  },
};
const p = new Proxy({ name: "Dave" }, handler);
console.log(p.name);
console.log(p.times7(6));
console.log(p.missing);

function shout(strings, ...values) {
  return strings.reduce((acc, s, i) => acc + s + (i < values.length ? String(values[i]).toUpperCase() : ""), "");
}
console.log(shout`hello ${"world"}, ${"metaprogramming"}!`);
