// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
const reps = 10000
let sink = 0

function nothing() {}

function identity(x) { return x }

function qsort(l) {
    if (l.length <= 1) return l
    return [
        ...qsort(l.slice(1).filter(y => y < l[0])),
        l[0],
        ...qsort(l.slice(1).filter(y => y >= l[0])),
    ]
}

function range(n) {
    return Array.from({ length: n }, (_, i) => i)
}

// microseconds per call of f, measured with Date as in the Rosetta Code solution
function report(label, f) {
    let start = new Date().valueOf()
    for (let i = 0; i < reps; i++) f()
    let end = new Date().valueOf()
    console.error(label + ' takes ' + ((end - start) * 1000 / reps) + ' microseconds per call')
}

console.log('nothing() -> none')
report('nothing()', () => nothing())
console.log('identity(1) -> ' + identity(1))
report('identity(1)', () => { sink += identity(1) })
console.log('pow(2, 30) -> ' + Math.pow(2, 30))
report('pow(2, 30)', () => { sink += Math.pow(2, 30) })
for (let n = 0; n < 10; n++) {
    console.log('qsort(range(' + n + ')) -> [' + qsort(range(n)).join(', ') + ']')
    report('qsort(range(' + n + '))', () => { sink += qsort(range(n)).length })
}
