// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const nand    = (a, b) => (a == false || b == false) ? true : (a == undefined || b == undefined) ? undefined : false
const not     = (a)    => nand(a, a)
const and     = (a, b) => not(nand(a, b))
const or      = (a, b) => nand(not(a), not(b))
const nor     = (a, b) => not(or(a, b))
const implies = (a, b) => nand(a, not(b))
const iff     = (a, b) => or(and(a, b), nor(a, b))
const xor     = (a, b) => not(iff(a, b))

// names as the other languages print them: operands padded to five columns (undefined is MAYBE)
const pad = (a) => a === undefined ? 'MAYBE' : a ? 'TRUE ' : 'FALSE'
const res = (a) => a === undefined ? 'MAYBE' : a ? 'TRUE' : 'FALSE'

const trit = [false, true, undefined]

let log = '\nTrit logical inverse, \'~\'\n';
for (let a of trit) log += `  ~${pad(a)} = ${res(not(a))}\n`
for (const [name, sym, f] of [['and', '&', and], ['or', '|', or], ['exclusive-or', '^', xor]]) {
    log += `\nTrit logical ${name}, '${sym}'\n`
    for (let a of trit)
        for (let b of trit) log += `  ${pad(a)} ${sym} ${pad(b)} = ${res(f(a, b))}\n`
}
console.log(log.trimEnd())
