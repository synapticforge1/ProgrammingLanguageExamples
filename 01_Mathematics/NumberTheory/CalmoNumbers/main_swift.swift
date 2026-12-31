// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let limit = 1000

func isPrime(_ n: Int) -> Bool {
    if n < 2 { return false }
    if n % 2 == 0 { return n == 2 }
    if n % 3 == 0 { return n == 3 }
    var d = 5
    while d * d <= n {
        if n % d == 0 { return false }
        d += 2
        if n % d == 0 { return false }
        d += 4
    }
    return true
}

func eligibleDivisors(_ n: Int) -> [Int] {
    var divs: [Int] = []
    if n < 1 { return divs }
    let k = n % 2 != 0 ? 2 : 1
    var i = k + 1
    while i * i <= n {
        if n % i == 0 {
            divs.append(i)
            let j = n / i
            if j != i { divs.append(j) }
        }
        i += k
    }
    if divs.count > 1 { divs.sort() }
    return divs
}

func join(_ values: [Int]) -> String {
    return values.map { String($0) }.joined(separator: ", ")
}

print("Calmo numbers under 1,000:")
print("Number  Eligible divisors           Partial sums")
print("------------------------------------------------")
for i in 2..<limit {
    let ed = eligibleDivisors(i)
    if ed.isEmpty || ed.count % 3 != 0 { continue }
    var isCalmo = true
    var ps: [Int] = []
    var j = 0
    while j < ed.count {
        let sum = ed[j] + ed[j + 1] + ed[j + 2]
        if !isPrime(sum) {
            isCalmo = false
            break
        }
        ps.append(sum)
        j += 3
    }
    if isCalmo {
        let num = String(i)
        let pad = String(repeating: " ", count: max(0, 3 - num.count))
        print("\(pad)\(num)     [\(join(ed))]  \t[\(join(ps))]")
    }
}
