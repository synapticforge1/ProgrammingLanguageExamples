// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3): its quick_sort and shell_sort are kept; bubble, insertion and radix sorts, which the RC JavaScript code lacks, are added from the Rosetta Code Java solution; the RC driver is replaced. See ATTRIBUTION.md.
function swap(a, i, j){
    var t = a[i]
    a[i] = a[j]
    a[j] = t
}

// Quick Sort

function quick_sort(a){
    function rec(l, r){
        if (l < r){
            var p = a[l + Math.floor((r - l + 1)*Math.random())]
            
            var i = l, j = l, k = r
            while (j <= k){
                if (a[j] < p){
                    swap(a, i++, j++)
                }
                else if (a[j] > p){
                    swap(a, j, k--)
                }
                else{
                    j++
                }
            }

            rec(l, i - 1)
            rec(k + 1, r)
        }
    }
    
    rec(0, a.length - 1)
}

// Shell Sort

function shell_sort(a){
    var n = a.length
    var gaps = [100894, 44842, 19930, 8858, 3937, 1750, 701, 301, 132, 57, 23, 10, 4, 1]
    
    for (let x of gaps){
        for (let i = x; i < n; i++){
            var t = a[i], j;
            for (j = i; j >= x && a[j - x] > t; j -= x){
                a[j] = a[j - x];
            }
            a[j] = t;
        }
    }
}

// Bubble, insertion and radix sorts (from the Rosetta Code Java solution)

function bubble_sort(a){
    let n = a.length
    while (n !== 0){
        let n2 = 0
        for (let i = 1; i < n; i++){
            if (a[i - 1] > a[i]){
                swap(a, i, i - 1)
                n2 = i
            }
        }
        n = n2
    }
}

function insertion_sort(a){
    for (let index = 1; index < a.length; index++){
        const value = a[index]
        let sub = index - 1
        while (sub >= 0 && a[sub] > value){
            a[sub + 1] = a[sub]
            sub--
        }
        a[sub + 1] = value
    }
}

function radix_sort(a){
    const max = Math.max(...a)
    for (let exponent = 1; Math.floor(max / exponent) > 0; exponent *= 10){
        const output = new Array(a.length).fill(0)
        const count = new Array(10).fill(0)
        for (let i = 0; i < a.length; i++) count[Math.floor(a[i] / exponent) % 10]++
        for (let i = 1; i <= 9; i++) count[i] += count[i - 1]
        for (let i = a.length - 1; i >= 0; i--){
            const t = Math.floor(a[i] / exponent) % 10
            output[count[t] - 1] = a[i]
            count[t]--
        }
        for (let i = 0; i < a.length; i++) a[i] = output[i]
    }
}

// Sequences (fixed-seed LCG so every language produces the same sequence)

const ones = (n) => new Array(n).fill(1)
const ascending = (n) => Array.from({ length: n }, (_, i) => i + 1)
function random(n){
    let state = 12345
    return Array.from({ length: n }, () => {
        state = (Math.imul(state, 1103515245) + 12345) & 0x7fffffff
        return 1 + (state >> 8) % (10 * n)
    })
}

// Test driver

const sorts = [["Bubble", bubble_sort], ["Insert", insertion_sort], ["Quick", quick_sort], ["Radix", radix_sort], ["Shell", shell_sort]]
const sequences = [["All Ones", ones], ["Ascending", ascending], ["Random", random]]

for (const n of [1, 10, 100, 300]){
    for (const [seqTitle, make] of sequences){
        for (const [sortTitle, sort] of sorts){
            const a = make(n)
            const start = performance.now()
            sort(a)
            const micros = Math.round((performance.now() - start) * 1000)
            let ok = true, sum = 0
            for (let i = 0; i < a.length; i++){
                if (i > 0 && a[i - 1] > a[i]) ok = false
                sum += a[i]
            }
            console.log(`${seqTitle} ${sortTitle} n=${n} sorted=${ok} sum=${sum}`)
            console.error(`time ${seqTitle} ${sortTitle} n=${n}: ${micros} us`)
        }
    }
}
